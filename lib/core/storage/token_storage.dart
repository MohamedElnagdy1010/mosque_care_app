import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  TokenStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _tokenKey = 'auth_token';

  Future<void> _pending = Future<void>.value();

  bool _blocked = false;

  Future<T> _serialize<T>(Future<T> Function() operation) {
    final result = _pending.then<T>((_) => operation());

    _pending = result.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {},
    );

    return result;
  }

  Future<void> saveToken(String token) {
    return _serialize(() async {
      final value = token.trim();

      if (value.isEmpty) {
        throw ArgumentError('Token cannot be empty.');
      }

      await _storage.write(key: _tokenKey, value: value);

      _blocked = false;
    });
  }

  Future<String?> readToken() {
    return _serialize(() async {
      if (_blocked) return null;

      return _storage.read(key: _tokenKey);
    });
  }

  Future<void> deleteToken() {
    return _serialize(() async {
      _blocked = true;

      await _storage.delete(key: _tokenKey);
    });
  }

  Future<bool> invalidateIfMatches(
    String expectedToken, {
    required void Function() onInvalidated,
  }) {
    return _serialize(() async {
      if (_blocked) return false;

      final currentToken = (await _storage.read(key: _tokenKey))?.trim();

      if (currentToken == null ||
          currentToken.isEmpty ||
          currentToken != expectedToken) {
        return false;
      }

      _blocked = true;

      try {
        await _storage.delete(key: _tokenKey);
      } finally {
        onInvalidated();
      }

      return true;
    });
  }
}
