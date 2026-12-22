import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract class TokenStorage {
  Future<String?> getAccessToken();
  Future<String?> getUserEmail();
  Future<void> saveSession({
    required String accessToken,
    required String email,
  });
  Future<bool> tryRefreshToken();
  Future<void> clearSession();
}

class SecureTokenStorage implements TokenStorage {
  const SecureTokenStorage([this._storage = const FlutterSecureStorage()]);

  static const String _accessTokenKey = 'lskk_access_token';
  static const String _userEmailKey = 'lskk_user_email';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> getAccessToken() => _storage.read(key: _accessTokenKey);

  @override
  Future<String?> getUserEmail() => _storage.read(key: _userEmailKey);

  @override
  Future<void> saveSession({
    required String accessToken,
    required String email,
  }) async {
    await _storage.write(key: _accessTokenKey, value: accessToken);
    await _storage.write(key: _userEmailKey, value: email);
  }

  @override
  Future<bool> tryRefreshToken() async {
    // Kontrak API latihan belum menyediakan endpoint refresh token.
    return false;
  }

  @override
  Future<void> clearSession() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _userEmailKey);
  }
}

final tokenStorageProvider = Provider<TokenStorage>(
  (ref) => const SecureTokenStorage(),
);
