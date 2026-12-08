import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_storage/get_storage.dart';

/// Keeps the API token in the platform keystore (Android Keystore / iOS
/// Keychain) instead of plain-text GetStorage.
///
/// Call [init] once in main() before runApp. After that [apiToken] is a
/// plain synchronous getter, so existing call sites stay simple.
class SecureStore {
  SecureStore._();

  static const _storage = FlutterSecureStorage();
  static const _kToken = 'api_token';
  static String _token = '';

  static String get apiToken => _token;

  static Future<void> init() async {
    try {
      _token = await _storage.read(key: _kToken) ?? '';
    } catch (_) {
      _token = ''; // keystore unreadable (e.g. restored backup): user logs in again
    }
    // One-time migration for users already logged in with the old build.
    final legacy = GetStorage();
    final old = legacy.read('api_token');
    if (old is String && old.isNotEmpty) {
      if (_token.isEmpty) await setApiToken(old);
      await legacy.remove('api_token');
    }
    // Plain-text password from the removed deliveryman login must never linger.
    await legacy.remove('userPassword');
  }

  static Future<void> setApiToken(String token) async {
    _token = token;
    try {
      await _storage.write(key: _kToken, value: token);
    } catch (_) {}
  }

  static Future<void> clear() async {
    _token = '';
    try {
      await _storage.deleteAll();
    } catch (_) {}
  }
}
