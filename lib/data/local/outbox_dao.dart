import 'dart:convert';

import 'local_database.dart';

class OutboxOp {
  static const create = 'create';
  static const update = 'update';
  static const delete = 'delete';
  static const upload = 'upload';
}

class OutboxItem {
  final String id;
  final String userId;
  final String entity;
  final String op;
  final String entityId;
  final Map<String, dynamic> payload;
  final String? filePath;
  final DateTime createdAt;
  final int attempts;
  final DateTime? nextAttemptAt;
  final String? lastError;
  final String status; // pending | failed | done

  const OutboxItem({
    required this.id,
    required this.userId,
    required this.entity,
    required this.op,
    required this.entityId,
    required this.payload,
    required this.createdAt,
    required this.attempts,
    required this.status,
    this.filePath,
    this.nextAttemptAt,
    this.lastError,
  });

  factory OutboxItem.fromRow(Map<String, Object?> row) => OutboxItem(
    id: row['id'] as String,
    userId: row['user_id'] as String,
    entity: row['entity'] as String,
    op: row['op'] as String,
    entityId: row['entity_id'] as String,
    payload: jsonDecode(row['payload'] as String) as Map<String, dynamic>,
    filePath: row['file_path'] as String?,
    createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at'] as int),
    attempts: (row['attempts'] as int?) ?? 0,
    nextAttemptAt: row['next_attempt_at'] == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(row['next_attempt_at'] as int),
    lastError: row['last_error'] as String?,
    status: row['status'] as String,
  );
}

class OutboxDao {
  final LocalDatabase _db;
  OutboxDao(this._db);

  void enqueue(OutboxItem item) {
    _db.db.execute(
      '''INSERT OR REPLACE INTO outbox
      (id,user_id,entity,op,entity_id,payload,file_path,created_at,attempts,next_attempt_at,last_error,status)
      VALUES(?,?,?,?,?,?,?,?,?,?,?,?)''',
      [
        item.id,
        item.userId,
        item.entity,
        item.op,
        item.entityId,
        jsonEncode(item.payload),
        item.filePath,
        item.createdAt.millisecondsSinceEpoch,
        item.attempts,
        item.nextAttemptAt?.millisecondsSinceEpoch,
        item.lastError,
        item.status,
      ],
    );
  }

  List<OutboxItem> pending(String userId, {int limit = 50}) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final rows = _db.db.select(
      '''SELECT * FROM outbox
         WHERE user_id = ? AND status = 'pending' AND (next_attempt_at IS NULL OR next_attempt_at <= ?)
         ORDER BY created_at ASC LIMIT ?''',
      [userId, now, limit],
    );
    return rows.map((r) => OutboxItem.fromRow(r)).toList();
  }

  /// Earliest scheduled retry that is still in the future.
  DateTime? nextRetryAt(String userId) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final rows = _db.db.select(
      'SELECT MIN(next_attempt_at) AS next_at FROM outbox '
      'WHERE user_id = ? AND status = \'pending\' AND next_attempt_at > ?',
      [userId, now],
    );
    final value = rows.first['next_at'];
    if (value == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(value as int);
  }

  int pendingCount(String userId) {
    final rows = _db.db.select(
      'SELECT COUNT(*) as c FROM outbox WHERE user_id = ? AND status = \'pending\'',
      [userId],
    );
    return (rows.first['c'] as int?) ?? 0;
  }

  void markDone(String id) {
    _db.db.execute('DELETE FROM outbox WHERE id = ?', [id]);
  }

  void markRetry(
    String id, {
    required int attempts,
    required DateTime nextAttemptAt,
    String? lastError,
  }) {
    _db.db.execute(
      'UPDATE outbox SET attempts = ?, next_attempt_at = ?, last_error = ?, status = \'pending\' WHERE id = ?',
      [attempts, nextAttemptAt.millisecondsSinceEpoch, lastError, id],
    );
  }

  void markFailed(String id, {required int attempts, String? lastError}) {
    _db.db.execute(
      'UPDATE outbox SET attempts = ?, last_error = ?, status = \'failed\', next_attempt_at = NULL WHERE id = ?',
      [attempts, lastError, id],
    );
  }

  List<OutboxItem> failed(String userId) {
    final rows = _db.db.select(
      'SELECT * FROM outbox WHERE user_id = ? AND status = \'failed\' ORDER BY created_at DESC',
      [userId],
    );
    return rows.map((r) => OutboxItem.fromRow(r)).toList();
  }
}
