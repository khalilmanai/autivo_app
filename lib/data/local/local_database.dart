import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../core/storage/db_key_service.dart';

/// Local SQLite cache/outbox.
///
/// The file lives in the app-sandboxed support directory and is encrypted with
/// SQLCipher. The key is stored in platform secure storage. If the key or the
/// SQLCipher build is unavailable, initialization fails closed: we never fall
/// back to a plaintext database.
class LocalDatabase {
  final DbKeyService _keyService;
  Database? _db;
  String? _path;

  LocalDatabase(this._keyService);

  Database get db {
    final d = _db;
    if (d == null) throw StateError('LocalDatabase not initialized');
    return d;
  }

  /// Whether the database is currently open. [wipeAll] and [close] swap the
  /// handle underneath, so async work in flight must re-check before touching
  /// [db].
  bool get isInitialized => _db != null;

  /// Opens the database at [databasePath] when given, otherwise at the
  /// app-sandboxed support directory. Tests pass an explicit temp path so no
  /// platform channel (path_provider) is involved.
  Future<void> init({String? databasePath}) async {
    if (_db != null) return;
    String path;
    if (databasePath != null) {
      path = databasePath;
      await Directory(p.dirname(path)).create(recursive: true);
    } else {
      final dir = await getApplicationSupportDirectory();
      await dir.create(recursive: true);
      path = p.join(dir.path, 'autivo_local.db');
    }
    final key = await _keyService.getOrCreateKey();

    var database = sqlite3.open(path);
    try {
      _configure(database, key);
      _assertEncrypted(database);
    } on SqliteException {
      database.close();
      // Legacy plaintext cache from before encryption was enabled: discard it
      // rather than downgrading to plaintext. It only ever held cached data.
      if (!await _isPlaintextFile(path)) rethrow;
      await _deleteFiles(path);
      database = sqlite3.open(path);
      _configure(database, key);
      _assertEncrypted(database);
    } catch (e) {
      database.close();
      rethrow;
    }

    _db = database;
    _path = path;
    _migrate();
  }

  void _configure(Database database, String key) {
    // PRAGMA key must be the first statement issued on a fresh connection.
    database.execute("PRAGMA key = '${_escapeLiteral(key)}';");
    // Verify the key before touching any tables: a wrong key throws here.
    database.execute('SELECT count(*) FROM sqlite_master;');
    database.execute('PRAGMA foreign_keys = ON;');
    database.execute('PRAGMA journal_mode = WAL;');
  }

  void _assertEncrypted(Database database) {
    final rows = database.select('PRAGMA cipher_version;');
    final version = rows.isEmpty ? '' : (rows.first.values.first as String?) ?? '';
    if (version.isEmpty) {
      throw StateError(
        'SQLCipher is unavailable: refusing to store local data in plaintext',
      );
    }
  }

  String _escapeLiteral(String value) => value.replaceAll("'", "''");

  Future<bool> _isPlaintextFile(String path) async {
    final file = File(path);
    if (!await file.exists()) return false;
    // Only the first 16 bytes matter; openRead() yields chunks, not bytes.
    final raf = await file.open();
    final bytes = await raf.read(16);
    await raf.close();
    try {
      return utf8.decode(bytes, allowMalformed: true) == 'SQLite format 3\x00';
    } on FormatException {
      return false;
    }
  }

  Future<void> _deleteFiles(String path) async {
    for (final suffix in ['', '-wal', '-shm']) {
      final file = File('$path$suffix');
      if (await file.exists()) await file.delete();
    }
  }

  void _migrate() {
    final d = db;
    d.execute('''
      CREATE TABLE IF NOT EXISTS cache_entries (
        key TEXT PRIMARY KEY,
        user_id TEXT NOT NULL DEFAULT '',
        entity TEXT NOT NULL,
        payload TEXT NOT NULL,
        updated_at INTEGER NOT NULL
      );
    ''');
    d.execute(
      'CREATE INDEX IF NOT EXISTS idx_cache_user_entity ON cache_entries(user_id, entity);',
    );
    d.execute('''
      CREATE TABLE IF NOT EXISTS outbox (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL DEFAULT '',
        entity TEXT NOT NULL,
        op TEXT NOT NULL,
        entity_id TEXT NOT NULL,
        payload TEXT NOT NULL,
        file_path TEXT,
        created_at INTEGER NOT NULL,
        attempts INTEGER NOT NULL DEFAULT 0,
        next_attempt_at INTEGER,
        last_error TEXT,
        status TEXT NOT NULL DEFAULT 'pending'
      );
    ''');
    d.execute(
      'CREATE INDEX IF NOT EXISTS idx_outbox_status ON outbox(status, next_attempt_at, created_at);',
    );
    d.execute('''
      CREATE TABLE IF NOT EXISTS kv (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      );
    ''');
  }

  Future<void> close() async {
    _db?.close();
    _db = null;
    _path = null;
  }

  /// Removes all cached data for one account. Pending outbox items are dropped
  /// with it so another account can never replay them.
  Future<void> wipeUser(String userId) async {
    if (_db == null) return;
    final d = db;
    d.execute('DELETE FROM cache_entries WHERE user_id = ?', [userId]);
    d.execute('DELETE FROM outbox WHERE user_id = ?', [userId]);
    d.execute('DELETE FROM kv WHERE key LIKE ?', ['user:$userId:%']);
  }

  /// Destroys the encrypted database, rotates its key and recreates an empty
  /// one. Called on logout and on account switch so cached data is
  /// unrecoverable and cannot leak into the next session.
  Future<void> wipeAll() async {
    // close() clears _path, so capture it (and avoid a second platform lookup)
    // before the database goes away.
    final path = _path ?? await _databasePath();
    await close();
    await _deleteFiles(path);
    await _keyService.rotateKey();
    await init(databasePath: path);
  }

  Future<String> _databasePath() async {
    final dir = await getApplicationSupportDirectory();
    return p.join(dir.path, 'autivo_local.db');
  }

  List<Map<String, dynamic>> getEntityList(String userId, String entity) {
    final rows = db.select(
      'SELECT payload FROM cache_entries WHERE user_id = ? AND entity = ? ORDER BY updated_at DESC',
      [userId, entity],
    );
    return rows
        .map((r) => jsonDecode(r['payload'] as String) as Map<String, dynamic>)
        .toList();
  }

  Map<String, dynamic>? getEntity(String userId, String entity, String id) {
    final rows = db.select(
      'SELECT payload FROM cache_entries WHERE key = ? LIMIT 1',
      [_k(userId, entity, id)],
    );
    if (rows.isEmpty) return null;
    return jsonDecode(rows.first['payload'] as String) as Map<String, dynamic>;
  }

  void upsertEntity(
    String userId,
    String entity,
    String id,
    Map<String, dynamic> payload, {
    int? updatedAt,
  }) {
    db.execute(
      'INSERT OR REPLACE INTO cache_entries(key,user_id,entity,payload,updated_at) VALUES(?,?,?,?,?)',
      [
        _k(userId, entity, id),
        userId,
        entity,
        jsonEncode(payload),
        updatedAt ?? DateTime.now().millisecondsSinceEpoch,
      ],
    );
  }

  void upsertEntitiesMerge(
    String userId,
    String entity,
    List<Map<String, dynamic>> items,
    String Function(Map<String, dynamic>) idOf,
  ) {
    final d = db;
    final remoteIds = items.map(idOf).toSet();
    d.execute('BEGIN');
    try {
      final pendingRows = d.select(
        "SELECT entity_id FROM outbox WHERE user_id=? AND entity=? AND status IN ('pending','failed')",
        [userId, entity],
      );
      final pendingIds = pendingRows.map((r) => r['entity_id'] as String).toSet();
      final localRows = d.select(
        'SELECT key FROM cache_entries WHERE user_id=? AND entity=?',
        [userId, entity],
      );
      for (final row in localRows) {
        final key = row['key'] as String;
        final parts = key.split('::');
        final id = parts.isNotEmpty ? parts.last : key;
        if (id.startsWith('local_') || pendingIds.contains(id)) {
          continue;
        }
        if (!remoteIds.contains(id)) {
          d.execute('DELETE FROM cache_entries WHERE key=?', [key]);
        }
      }
      final stmt = d.prepare(
        'INSERT OR REPLACE INTO cache_entries(key,user_id,entity,payload,updated_at) VALUES(?,?,?,?,?)',
      );
      final now = DateTime.now().millisecondsSinceEpoch;
      for (final item in items) {
        final id = idOf(item);
        if (id.isEmpty) continue;
        if (pendingIds.contains(id)) continue;
        stmt.execute([
          _k(userId, entity, id),
          userId,
          entity,
          jsonEncode(item),
          now,
        ]);
      }
      stmt.close();
      d.execute('COMMIT');
    } catch (_) {
      d.execute('ROLLBACK');
      rethrow;
    }
  }

  void deleteEntity(String userId, String entity, String id) {
    db.execute('DELETE FROM cache_entries WHERE key = ?', [_k(userId, entity, id)]);
  }

  String _k(String userId, String entity, String id) =>
      '$userId::$entity::$id';

  String? kvGet(String key) {
    final rows = db.select('SELECT value FROM kv WHERE key = ? LIMIT 1', [key]);
    if (rows.isEmpty) return null;
    return rows.first['value'] as String;
  }

  void kvSet(String key, String value) {
    db.execute('INSERT OR REPLACE INTO kv(key,value) VALUES(?,?)', [key, value]);
  }

  void kvDelete(String key) {
    db.execute('DELETE FROM kv WHERE key = ?', [key]);
  }
}
