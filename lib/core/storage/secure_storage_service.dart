import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/storage_keys.dart';

class SecureStorageService {
  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  Future<void> saveToken(String token) async {
    await _storage.write(key: StorageKeys.authToken, value: token);
  }

  Future<String?> getToken() async {
    return _storage.read(key: StorageKeys.authToken);
  }

  Future<void> saveDeviceId(String deviceId) async {
    await _storage.write(key: StorageKeys.deviceId, value: deviceId);
  }

  Future<String?> getDeviceId() async {
    return _storage.read(key: StorageKeys.deviceId);
  }

  Future<void> saveUserJson(String userJson) async {
    await _storage.write(key: StorageKeys.cachedUser, value: userJson);
  }

  Future<String?> getUserJson() async {
    return _storage.read(key: StorageKeys.cachedUser);
  }

  Future<void> saveLocale(String code) async {
    await _storage.write(key: StorageKeys.appLocale, value: code);
  }

  Future<String?> getLocale() async {
    return _storage.read(key: StorageKeys.appLocale);
  }

  Future<void> setOnboardingSeen(bool seen) async {
    await _storage.write(
      key: StorageKeys.onboardingSeen,
      value: seen ? 'true' : 'false',
    );
  }

  Future<bool> hasSeenOnboarding() async {
    final val = await _storage.read(key: StorageKeys.onboardingSeen);
    return val == 'true';
  }

  Future<void> clearAuthSession() async {
    await _storage.delete(key: StorageKeys.authToken);
    await _storage.delete(key: StorageKeys.cachedUser);
  }
}
