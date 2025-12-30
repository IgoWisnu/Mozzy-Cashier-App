import 'package:get/get.dart';
import '../models/user_model.dart';
import '../providers/api_provider.dart';
import '../providers/storage_provider.dart';

/// Authentication response model
class AuthResponse {
  final String token;
  final String? refreshToken;
  final UserModel user;
  final List<dynamic>? accessibleOutlets;

  AuthResponse({
    required this.token,
    this.refreshToken,
    required this.user,
    this.accessibleOutlets,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? {};
    return AuthResponse(
      token: json['token'] as String? ?? json['access_token'] as String,
      refreshToken: json['refresh_token'] as String?,
      user: UserModel.fromJson(data['user'] as Map<String, dynamic>),
      accessibleOutlets: data['accessibleOutlets'] as List<dynamic>?,
    );
  }
}

/// Authentication repository
class AuthRepository {
  final ApiProvider _api = Get.find<ApiProvider>();
  final StorageProvider _storage = Get.find<StorageProvider>();

  /// Login with email and password
  Future<AuthResponse> login(String email, String password) async {
    final response = await _api.post(
      '/auth/login',
      data: {
        'email': email,
        'password': password,
      },
    );

    final authResponse = AuthResponse.fromJson(response.data);

    // Cache tokens and user data
    await _storage.cacheToken(authResponse.token);
    if (authResponse.refreshToken != null) {
      await _storage.saveRefreshToken(authResponse.refreshToken!);
    }
    await _storage.saveUser(authResponse.user.toJson());

    return authResponse;
  }

  /// Register new user
  Future<AuthResponse> register({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    final response = await _api.post(
      '/auth/register',
      data: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': password,
        if (phone != null) 'phone': phone,
      },
    );

    final authResponse = AuthResponse.fromJson(response.data);

    // Cache tokens and user data
    await _storage.cacheToken(authResponse.token);
    if (authResponse.refreshToken != null) {
      await _storage.saveRefreshToken(authResponse.refreshToken!);
    }
    await _storage.saveUser(authResponse.user.toJson());

    return authResponse;
  }

  /// Logout
  Future<void> logout() async {
    try {
      await _api.post('/auth/logout');
    } catch (e) {
      // Ignore logout API errors, still clear local data
    } finally {
      await _storage.clearAll();
    }
  }

  /// Refresh token
  Future<String?> refreshToken() async {
    final refreshToken = await _storage.getRefreshToken();
    if (refreshToken == null) return null;

    try {
      final response = await _api.post(
        '/auth/refresh',
        data: {'refresh_token': refreshToken},
      );

      final newToken = response.data['token'] as String;
      await _storage.cacheToken(newToken);

      if (response.data['refresh_token'] != null) {
        await _storage.saveRefreshToken(response.data['refresh_token']);
      }

      return newToken;
    } catch (e) {
      await _storage.clearTokens();
      return null;
    }
  }

  /// Get current user profile
  Future<UserModel> getProfile() async {
    final response = await _api.get('/auth/profile');
    final data = response.data['data'] as Map<String, dynamic>? ?? response.data;
    final userMap = data['user'] as Map<String, dynamic>? ?? data;
    final user = UserModel.fromJson(userMap);
    await _storage.saveUser(user.toJson());
    return user;
  }

  /// Update user profile
  Future<UserModel> updateProfile({
    String? name,
    String? phone,
    String? avatar,
  }) async {
    final response = await _api.put(
      '/auth/profile',
      data: {
        if (name != null) 'name': name,
        if (phone != null) 'phone': phone,
        if (avatar != null) 'avatar': avatar,
      },
    );

    final data = response.data['data'] as Map<String, dynamic>? ?? response.data;
    final userMap = data['user'] as Map<String, dynamic>? ?? data;
    final user = UserModel.fromJson(userMap);
    await _storage.saveUser(user.toJson());
    return user;
  }

  /// Check if user is logged in
  bool isLoggedIn() {
    return _storage.getToken() != null;
  }

  /// Get cached user
  UserModel? getCachedUser() {
    final userData = _storage.getUser();
    if (userData == null) return null;
    return UserModel.fromJson(userData);
  }
}
