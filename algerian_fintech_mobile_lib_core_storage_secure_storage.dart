import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract class StorageKeys {
  static const String accessToken  = 'access_token';
  static const String refreshToken = 'refresh_token';
  static const String pinHash      = 'pin_hash';
  static const String userId       = 'user_id';
  static const String userPhone    = 'user_phone';
}

class SecureStorage {
  const SecureStorage(this._storage);

  final FlutterSecureStorage _storage;

  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  Future<String?> read(String key) => _storage.read(key: key);

  Future<void> delete(String key) => _storage.delete(key: key);

  Future<void> deleteAll() => _storage.deleteAll();

  // ── Convenience ──────────────────────────────────────────
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await Future.wait([
      write(StorageKeys.accessToken, accessToken),
      write(StorageKeys.refreshToken, refreshToken),
    ]);
  }

  Future<String?> get accessToken => read(StorageKeys.accessToken);
  Future<String?> get refreshToken => read(StorageKeys.refreshToken);

  Future<bool> get hasSession async =>
      (await accessToken) != null && (await refreshToken) != null;

  Future<void> clearSession() async {
    await Future.wait([
      delete(StorageKeys.accessToken),
      delete(StorageKeys.refreshToken),
    ]);
  }
}
