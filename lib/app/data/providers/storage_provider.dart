import 'package:get_storage/get_storage.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Storage provider for local data persistence
class StorageProvider {
  late final GetStorage _box;
  late final FlutterSecureStorage _secureStorage;

  // Storage keys
  static const String keyToken = 'auth_token';
  static const String keyRefreshToken = 'refresh_token';
  static const String keyUser = 'user_data';
  static const String keyThemeMode = 'theme_mode';
  static const String keyOnboarded = 'onboarded';

  StorageProvider() {
    _box = GetStorage();
    _secureStorage = const FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
      iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
    );
  }

  /// Initialize storage - call before runApp
  static Future<void> init() async {
    await GetStorage.init();
  }

  // ============ Token Management (Secure) ============

  /// Save auth token securely
  Future<void> saveToken(String token) async {
    await _secureStorage.write(key: keyToken, value: token);
  }

  /// Get auth token
  String? getToken() {
    // For sync access, we cache the token in GetStorage after login
    return _box.read<String>(keyToken);
  }

  /// Get auth token async (from secure storage)
  Future<String?> getTokenAsync() async {
    return await _secureStorage.read(key: keyToken);
  }

  /// Save refresh token securely
  Future<void> saveRefreshToken(String token) async {
    await _secureStorage.write(key: keyRefreshToken, value: token);
  }

  /// Get refresh token
  Future<String?> getRefreshToken() async {
    return await _secureStorage.read(key: keyRefreshToken);
  }

  /// Cache token for sync access (call after login)
  Future<void> cacheToken(String token) async {
    await saveToken(token);
    await _box.write(keyToken, token);
  }

  /// Clear all tokens
  Future<void> clearTokens() async {
    await _secureStorage.delete(key: keyToken);
    await _secureStorage.delete(key: keyRefreshToken);
    await _box.remove(keyToken);
  }

  // ============ User Data ============

  /// Save user data as JSON
  Future<void> saveUser(Map<String, dynamic> userData) async {
    await _box.write(keyUser, userData);
  }

  /// Get user data
  Map<String, dynamic>? getUser() {
    return _box.read<Map<String, dynamic>>(keyUser);
  }

  /// Clear user data
  Future<void> clearUser() async {
    await _box.remove(keyUser);
  }

  // ============ App Settings ============

  /// Save theme mode
  Future<void> saveThemeMode(String mode) async {
    await _box.write(keyThemeMode, mode);
  }

  /// Get theme mode
  String getThemeMode() {
    return _box.read<String>(keyThemeMode) ?? 'system';
  }

  /// Check if user completed onboarding
  bool isOnboarded() {
    return _box.read<bool>(keyOnboarded) ?? false;
  }

  /// Set onboarding complete
  Future<void> setOnboarded(bool value) async {
    await _box.write(keyOnboarded, value);
  }

  // ============ Generic Storage ============

  /// Write any value
  Future<void> write<T>(String key, T value) async {
    await _box.write(key, value);
  }

  /// Read any value
  T? read<T>(String key) {
    return _box.read<T>(key);
  }

  /// Remove a key
  Future<void> remove(String key) async {
    await _box.remove(key);
  }

  /// Check if key exists
  bool hasData(String key) {
    return _box.hasData(key);
  }

  /// Clear all storage
  Future<void> clearAll() async {
    await _box.erase();
    await _secureStorage.deleteAll();
  }
}
