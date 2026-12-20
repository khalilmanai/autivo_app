import 'dart:convert';
import 'dart:io';

import 'package:autivo/core/storage/db_key_service.dart';
import 'package:autivo/core/storage/secure_storage_service.dart';
import 'package:autivo/data/local/local_database.dart';
import 'package:path/path.dart' as p;

/// Fixed database key so SQLCipher does not touch platform secure storage.
class FakeDbKeyService extends DbKeyService {
  static const _key = 'unit-test-database-key-0123456789abcdef';

  @override
  Future<String> getOrCreateKey() async => _key;

  @override
  Future<void> deleteKey() async {}

  @override
  Future<String> rotateKey() async => _key;
}

/// In-memory stand-in for [SecureStorageService]: no platform channel.
class FakeSecureStorageService extends SecureStorageService {
  String? accessToken;
  String? refreshToken;
  String? userId;
  String? userEmail;
  Map<String, dynamic>? cachedProfile;
  bool accessTokenExpired = false;
  int clearAuthCalls = 0;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
    int? accessTokenExpiresIn,
    String? refreshTokenExpiresAt,
  }) async {
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
  }

  @override
  Future<String?> getAccessToken() async => accessToken;

  @override
  Future<String?> getRefreshToken() async => refreshToken;

  @override
  Future<bool> isAccessTokenExpired() async => accessTokenExpired;

  @override
  Future<void> clearAuth() async {
    clearAuthCalls++;
    accessToken = null;
    refreshToken = null;
    userId = null;
    userEmail = null;
    cachedProfile = null;
  }

  @override
  Future<void> saveUserId(String userId) async => this.userId = userId;

  @override
  Future<String?> getUserId() async => userId;

  @override
  Future<void> saveUserEmail(String email) async => userEmail = email;

  @override
  Future<String?> getUserEmail() async => userEmail;

  @override
  Future<void> saveCachedProfile(Map<String, dynamic> profileJson) async =>
      cachedProfile = profileJson;

  @override
  Future<Map<String, dynamic>?> getCachedProfile() async => cachedProfile;

  @override
  Future<void> clearCachedProfile() async => cachedProfile = null;
}

/// An opened temp database plus the directory holding it, so a test can clean
/// up after itself without going near path_provider.
class TempDatabase {
  TempDatabase(this.db, this.directory);

  final LocalDatabase db;
  final Directory directory;

  String get path => p.join(directory.path, 'autivo_local.db');

  Future<void> dispose() async {
    await db.close();
    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }
  }
}

/// Opens a real SQLCipher database in a temp directory.
Future<TempDatabase> openTempDatabase() async {
  final directory = await Directory.systemTemp.createTemp('autivo_offline_');
  final db = LocalDatabase(FakeDbKeyService());
  await db.init(databasePath: p.join(directory.path, 'autivo_local.db'));
  return TempDatabase(db, directory);
}

/// The profile JSON shape AuthViewModel restores on offline startup.
Map<String, dynamic> sampleProfileJson({
  String id = 'user-1',
  String email = 'driver@example.com',
}) => {
  'id': id,
  'firstName': 'Khalil',
  'lastName': 'Manai',
  'email': email,
  'isEmailVerified': true,
  'isActive': true,
  'authProvider': 'email',
  'preferences': {'language': 'en', 'distanceUnit': 'km', 'currency': 'TND'},
  'createdAt': '2026-01-01T00:00:00.000',
  'updatedAt': '2026-01-01T00:00:00.000',
};

/// A plausible token pair for the fake auth repository.
Map<String, dynamic> sampleTokensJson() => {
  'accessToken': 'access-token',
  'refreshToken': 'refresh-token',
  'tokenType': 'Bearer',
  'accessTokenExpiresIn': 900,
  'refreshTokenExpiresAt': '2027-01-01T00:00:00.000',
};

String encodeJson(Map<String, dynamic> json) => jsonEncode(json);
