import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  test('SQLCipher is available so the local cache can be encrypted', () {
    final db = sqlite3.openInMemory();
    addTearDown(db.close);

    db.execute('CREATE TABLE probe (a INTEGER);');
    db.execute('INSERT INTO probe VALUES (1);');
    expect(db.select('SELECT count(*) AS c FROM probe;').first['c'], 1);

    // LocalDatabase.init() fails closed without this: it refuses to store
    // cached vehicles and outbox items in a plaintext file.
    final cipher = db.select('PRAGMA cipher_version;');
    expect(cipher, isNotEmpty);
    expect(cipher.first.values.first, isA<String>());
    expect(cipher.first.values.first as String, isNotEmpty);
  });
}
