import 'package:dio/dio.dart' as dio;
import 'package:get/get.dart';
import 'storage_provider.dart';

/// API provider with Dio HTTP client
class ApiProvider {
  late final dio.Dio _dio;
  final StorageProvider _storage = Get.find<StorageProvider>();

  // TODO: Update with your actual API base URL
  // Use 10.0.2.2 for Android Emulator, 127.0.0.1 for others
  static String get baseUrl {
    if (GetPlatform.isAndroid) {
      return 'http://10.0.2.2:3001/api/v1';
    }
    return 'http://127.0.0.1:3001/api/v1';
  }

  /// Server base URL for static assets (without /api/v1)
  static String get serverUrl {
    if (GetPlatform.isAndroid) {
      return 'http://10.0.2.2:3001';
    }
    return 'http://127.0.0.1:3001';
  }

  /// Helper to get full URL for images/static assets
  static String getImageUrl(String? relativePath) {
    if (relativePath == null || relativePath.isEmpty) return '';
    if (relativePath.startsWith('http'))
      return relativePath; // Already full URL
    return '$serverUrl$relativePath';
  }

  ApiProvider() {
    _dio = dio.Dio(
      dio.BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _setupInterceptors();
  }

  void _setupInterceptors() {
    _dio.interceptors.add(
      dio.InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Add auth token if available
          final token = _storage.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          return handler.next(response);
        },
        onError: (error, handler) async {
          // Handle 401 unauthorized - token expired
          if (error.response?.statusCode == 401) {
            // Clear storage and redirect to login
            await _storage.clearAll();
            Get.offAllNamed('/login');
          }
          return handler.next(error);
        },
      ),
    );

    // Add logging interceptor in debug mode
    _dio.interceptors.add(
      dio.LogInterceptor(requestBody: true, responseBody: true, error: true),
    );
  }

  /// GET request
  Future<dio.Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    dio.Options? options,
  }) async {
    try {
      return await _dio.get(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } on dio.DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// POST request
  Future<dio.Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    dio.Options? options,
  }) async {
    try {
      return await _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on dio.DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// PUT request
  Future<dio.Response> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    dio.Options? options,
  }) async {
    try {
      return await _dio.put(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on dio.DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// DELETE request
  Future<dio.Response> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    dio.Options? options,
  }) async {
    try {
      return await _dio.delete(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on dio.DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Handle Dio errors
  Exception _handleError(dio.DioException error) {
    String message;

    switch (error.type) {
      case dio.DioExceptionType.connectionTimeout:
      case dio.DioExceptionType.sendTimeout:
      case dio.DioExceptionType.receiveTimeout:
        message = 'Connection timeout. Please check your internet connection.';
        break;
      case dio.DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final responseData = error.response?.data;

        if (responseData is Map && responseData['message'] != null) {
          message = responseData['message'];
        } else {
          switch (statusCode) {
            case 400:
              message = 'Bad request';
              break;
            case 401:
              message = 'Unauthorized. Please login again.';
              break;
            case 403:
              message = 'Access denied';
              break;
            case 404:
              message = 'Resource not found';
              break;
            case 422:
              message = 'Validation error';
              break;
            case 500:
              message = 'Internal server error';
              break;
            default:
              message = 'Something went wrong. Please try again.';
          }
        }
        break;
      case dio.DioExceptionType.cancel:
        message = 'Request cancelled';
        break;
      case dio.DioExceptionType.connectionError:
        message = 'No internet connection';
        break;
      default:
        message = 'Something went wrong. Please try again.';
    }

    return Exception(message);
  }
}
