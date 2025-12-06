// lib/services/api_service.dart
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:iTech/models/api_response.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  // static const String _baseUrl = 'http://192.168.0.121:8000/api';
  static const String _baseUrl = 'https://itech.miomi.dev/api';
  static const String _tokenKey = 'auth_token';

  late Dio _dio;
  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();

    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Add auth token if available
          final token = await _getAuthToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
            if (kDebugMode) {
              print('🔐 Sending token: ${token.substring(0, 20)}...');
              print('📤 Headers: ${options.headers}');
            }
          } else {
            if (kDebugMode) {
              print('❌ No token found in storage');
            }
          }
          return handler.next(options);
        },
        onError: (DioException error, handler) async {
          // Handle token expiration
          if (error.response?.statusCode == 401) {
            if (kDebugMode) {
              print('🚨 401 Unauthorized - Token might be invalid');
              print('📝 Response: ${error.response?.data}');
            }
            await _handleTokenExpired();
          }
          return handler.next(error);
        },
      ),
    );
    // Add interceptors
    _dio.interceptors.add(
      LogInterceptor(
        request: true,
        requestBody: true,
        responseBody: true,
        requestHeader: true,
        responseHeader: false,
        error: true,
        logPrint: (object) {
          if (kDebugMode) {
            print(object);
          }
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Add auth token if available
          final token = await _getAuthToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException error, handler) async {
          // Handle token expiration
          if (error.response?.statusCode == 401) {
            await _handleTokenExpired();
          }
          return handler.next(error);
        },
      ),
    );
  }

  Future<String?> _getAuthToken() async {
    return _prefs.getString(_tokenKey);
  }

  Future<void> saveAuthToken(String token) async {
    try {
      final success = await _prefs.setString(_tokenKey, token);
      if (kDebugMode) {
        print('💾 saveAuthToken called');
        print('🔑 Token to save: ${token.substring(0, 20)}...');
        print('✅ SharedPreferences setString result: $success');

        // Immediate verification
        final verifyToken = _prefs.getString(_tokenKey);
        print('🔍 Immediate verification: ${verifyToken != null}');
        if (verifyToken != null) {
          print('📋 Verified token: ${verifyToken.substring(0, 20)}...');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('💥 Error saving token: $e');
      }
    }
  }

  Future<void> removeAuthToken() async {
    await _prefs.remove(_tokenKey);
    if (kDebugMode) {
      print('Token removed');
    }
  }

  Future<bool> hasToken() async {
    return _prefs.containsKey(_tokenKey);
  }

  Future<void> _handleTokenExpired() async {
    // Remove expired token
    await removeAuthToken();

    // You can add logic to refresh token here if needed
    // Or navigate to login page
    if (kDebugMode) {
      print('Token expired, removed from storage');
    }
  }

  // Generic GET method
  Future<ApiResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _dio.get(
        path,
        queryParameters: queryParameters,
        options: options,
      );

      return _handleResponse<T>(response, fromJson);
    } on DioException catch (e) {
      return _handleError<T>(e);
    } catch (e) {
      return ApiResponse<T>(
        success: false,
        message: 'Unexpected error: $e',
        data: null,
      );
    }
  }

  // Generic POST method
  Future<ApiResponse<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    T Function(dynamic)? fromJson,
    bool saveToken = false,
  }) async {
    try {
      final response = await _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );

      // Auto-save token jika ini adalah login/register request
      if (saveToken && response.data != null) {
        await _autoSaveToken(response.data);
      }

      return _handleResponse<T>(response, fromJson);
    } on DioException catch (e) {
      return _handleError<T>(e);
    } catch (e) {
      return ApiResponse<T>(
        success: false,
        message: 'Unexpected error: $e',
        data: null,
      );
    }
  }

  // Generic PUT method
  Future<ApiResponse<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _dio.put(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );

      return _handleResponse<T>(response, fromJson);
    } on DioException catch (e) {
      return _handleError<T>(e);
    } catch (e) {
      return ApiResponse<T>(
        success: false,
        message: 'Unexpected error: $e',
        data: null,
      );
    }
  }

  // Generic PATCH method
  Future<ApiResponse<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _dio.patch(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );

      return _handleResponse<T>(response, fromJson);
    } on DioException catch (e) {
      return _handleError<T>(e);
    } catch (e) {
      return ApiResponse<T>(
        success: false,
        message: 'Unexpected error: $e',
        data: null,
      );
    }
  }

  // Generic DELETE method
  Future<ApiResponse<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _dio.delete(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );

      return _handleResponse<T>(response, fromJson);
    } on DioException catch (e) {
      return _handleError<T>(e);
    } catch (e) {
      return ApiResponse<T>(
        success: false,
        message: 'Unexpected error: $e',
        data: null,
      );
    }
  }

  // Upload file
  Future<ApiResponse<T>> uploadFile<T>(
    String path,
    String filePath, {
    String fieldName = 'file',
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    T Function(dynamic)? fromJson,
    ProgressCallback? onSendProgress,
  }) async {
    try {
      final formData = FormData.fromMap({
        ...?data,
        fieldName: await MultipartFile.fromFile(filePath),
      });

      final response = await _dio.post(
        path,
        data: formData,
        queryParameters: queryParameters,
        options: options,
        onSendProgress: onSendProgress,
      );

      return _handleResponse<T>(response, fromJson);
    } on DioException catch (e) {
      return _handleError<T>(e);
    } catch (e) {
      return ApiResponse<T>(
        success: false,
        message: 'Unexpected error: $e',
        data: null,
      );
    }
  }

  // Upload multiple files
  Future<ApiResponse<T>> uploadMultipleFiles<T>(
    String path, {
    required List<String> filePaths,
    String fieldName = 'files',
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    T Function(dynamic)? fromJson,
    ProgressCallback? onSendProgress,
  }) async {
    try {
      final formData = FormData.fromMap({...?data});

      // Add multiple files
      for (var filePath in filePaths) {
        formData.files.add(
          MapEntry(fieldName, await MultipartFile.fromFile(filePath)),
        );
      }

      final response = await _dio.post(
        path,
        data: formData,
        queryParameters: queryParameters,
        options: options,
        onSendProgress: onSendProgress,
      );

      return _handleResponse<T>(response, fromJson);
    } on DioException catch (e) {
      return _handleError<T>(e);
    } catch (e) {
      return ApiResponse<T>(
        success: false,
        message: 'Unexpected error: $e',
        data: null,
      );
    }
  }

  // Download file
  Future<Response> downloadFile(
    String path,
    String savePath, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    ProgressCallback? onReceiveProgress,
  }) async {
    return await _dio.download(
      path,
      savePath,
      queryParameters: queryParameters,
      options: options,
      onReceiveProgress: onReceiveProgress,
    );
  }

  // Handle successful response
  ApiResponse<T> _handleResponse<T>(
    Response response,
    T Function(dynamic)? fromJson,
  ) {
    final responseData = response.data;

    if (responseData is Map<String, dynamic>) {
      final apiResponse = ApiResponse<T>.fromJson(responseData, fromJson);
      return apiResponse;
    }

    return ApiResponse<T>(
      success: false,
      message: 'Invalid response format',
      data: null,
    );
  }

  // Handle Dio error
  ApiResponse<T> _handleError<T>(DioException e) {
    String message = 'An error occurred';

    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      message = 'Connection timeout';
    } else if (e.type == DioExceptionType.connectionError) {
      message = 'No internet connection';
    } else if (e.type == DioExceptionType.badResponse) {
      if (e.response?.data != null) {
        try {
          final errorData = e.response!.data;
          if (errorData is Map<String, dynamic>) {
            message = errorData['message'] ?? 'Server error';

            // Handle validation errors
            if (errorData['errors'] != null) {
              final errors = errorData['errors'] as Map<String, dynamic>;
              if (errors.isNotEmpty) {
                final firstError = errors.values.first;
                if (firstError is List && firstError.isNotEmpty) {
                  message = firstError.first.toString();
                }
              }
            }
          } else if (errorData is String) {
            message = errorData;
          }
        } catch (_) {
          message = 'Server error: ${e.response?.statusCode}';
        }
      } else {
        message = 'Server error: ${e.response?.statusCode}';
      }
    } else if (e.type == DioExceptionType.cancel) {
      message = 'Request cancelled';
    } else {
      message = e.message ?? 'Unknown error';
    }

    return ApiResponse<T>(success: false, message: message, data: null);
  }

  // Helper untuk auto-save token dari response
  // Helper untuk auto-save token dari response
  Future<void> _autoSaveToken(dynamic responseData) async {
    if (responseData is Map<String, dynamic>) {
      if (kDebugMode) {
        print('🔍 Analyzing response structure...');
        print('📊 Root keys: ${responseData.keys}');
      }

      // Cek berbagai struktur response yang mungkin
      String? token;

      // Struktur 1: response.data.access_token
      if (responseData['access_token'] != null) {
        token = responseData['access_token'];
        if (kDebugMode) print('✅ Found token at root level');
      }
      // Struktur 2: response.data.data.access_token
      else if (responseData['data'] is Map<String, dynamic>) {
        final data = responseData['data'] as Map<String, dynamic>;
        if (data['access_token'] != null) {
          token = data['access_token'];
          if (kDebugMode) print('✅ Found token in data object');
        }
      }
      // Struktur 3: response.token
      else if (responseData['token'] != null) {
        token = responseData['token'];
        if (kDebugMode) print('✅ Found token as "token" key');
      }

      if (token != null) {
        await saveAuthToken(token);
        if (kDebugMode) {
          print('💾 Token saved: ${token.substring(0, 20)}...');
        }
      } else {
        if (kDebugMode) {
          print('❌ No token found in response');
          print('🔍 Full response structure:');
          _printNestedStructure(responseData, 0);
        }
      }
    } else {
      if (kDebugMode) {
        print(
          '❌ Response data is not a Map, type: ${responseData.runtimeType}',
        );
      }
    }
  }

  // Helper untuk print nested structure
  void _printNestedStructure(dynamic data, int indent) {
    final spaces = '  ' * indent;
    if (data is Map) {
      data.forEach((key, value) {
        print('$spaces$key: ${value.runtimeType}');
        if (value is Map || value is List) {
          _printNestedStructure(value, indent + 1);
        }
      });
    } else if (data is List) {
      for (int i = 0; i < data.length; i++) {
        print('$spaces[$i]: ${data[i].runtimeType}');
        _printNestedStructure(data[i], indent + 1);
      }
    }
  }

  // Cancel token for canceling requests
  CancelToken createCancelToken() {
    return CancelToken();
  }

  // Clear all stored data (for logout)
  Future<void> clearAllData() async {
    await removeAuthToken();
    // Add other data clearing here if needed
  }

  // Get current base URL
  String get baseUrl => _baseUrl;

  // Update base URL (useful for dynamic environments)
  void updateBaseUrl(String newBaseUrl) {
    _dio.options.baseUrl = newBaseUrl;
  }

  // Add custom headers
  void updateHeaders(Map<String, dynamic> headers) {
    _dio.options.headers.addAll(headers);
  }

  // Remove specific header
  void removeHeader(String key) {
    _dio.options.headers.remove(key);
  }

  // Get current headers
  Map<String, dynamic> get headers => _dio.options.headers;

  // Set request timeout
  void setTimeout(Duration timeout) {
    _dio.options.connectTimeout = timeout;
    _dio.options.receiveTimeout = timeout;
    _dio.options.sendTimeout = timeout;
  }

  // Check if token exists and is valid (basic check)
  Future<bool> isTokenValid() async {
    final token = await _getAuthToken();
    return token != null && token.isNotEmpty;
  }

  // Get stored token (for debugging purposes)
  Future<String?> getStoredToken() async {
    return _getAuthToken();
  }
}
