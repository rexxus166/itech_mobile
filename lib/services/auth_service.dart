// lib/services/auth_service.dart
import 'package:flutter/foundation.dart';
import 'package:iTech/models/api_response.dart';
import 'package:iTech/models/user.dart';
import 'package:iTech/services/api_service.dart' hide ApiResponse;
import 'package:iTech/services/user_session.dart';

class AuthService {
  final ApiService _apiService = ApiService();
  final UserSession _userSession = UserSession();

  // LOGIN
  Future<ApiResponse<AuthResponse>> login({
    required String email,
    required String password,
  }) async {
    if (kDebugMode) {
      print('🔐 Attempting login for: $email');
    }

    final response = await _apiService.post<AuthResponse>(
      '/login',
      data: {'email': email, 'password': password},
      fromJson: (json) => AuthResponse.fromJson(json),
      saveToken: true,
    );

    if (response.success && response.data != null) {
      if (kDebugMode) {
        print('✅ Login successful');
        print('👤 User: ${response.data!.user.name}');
      }

      // === TAMBAHAN PENTING: PAKSA SIMPAN TOKEN ===
      final token = response.data!.accessToken;
      await _apiService.saveAuthToken(token);

      if (kDebugMode) {
        print('💾 FORCE SAVE TOKEN SUCCESS: ${token.substring(0, 10)}...');
      }
      // ============================================

      _userSession.login(response.data!.user);
    } else {
      if (kDebugMode) {
        print('❌ Login failed: ${response.message}');
      }
    }

    return response;
  }

  // REGISTER
  Future<ApiResponse<AuthResponse>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await _apiService.post<AuthResponse>(
      '/register',
      data: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
      fromJson: (json) => AuthResponse.fromJson(json),
      saveToken: true, // Auto-save token
    );

    // Update user session jika register berhasil
    if (response.success && response.data != null) {
      // === TAMBAHAN PENTING: PAKSA SIMPAN TOKEN JUGA DISINI ===
      await _apiService.saveAuthToken(response.data!.accessToken);
      // ========================================================

      _userSession.login(response.data!.user);
    }

    return response;
  }

  Future<ApiResponse<AuthResponse>> googleLogin({
    required String googleId,
    required String name,
    required String email,
  }) async {
    final response = await _apiService.post<AuthResponse>(
      '/google-login',
      data: {'google_id': googleId, 'name': name, 'email': email},
      fromJson: (json) => AuthResponse.fromJson(json),
      saveToken: true, // Auto-save token
    );

    // Update user session jika login berhasil
    if (response.success && response.data != null) {
      // === TAMBAHAN PENTING ===
      await _apiService.saveAuthToken(response.data!.accessToken);

      _userSession.login(response.data!.user);
    }

    return response;
  }

  Future<ApiResponse<void>> logout() async {
    final response = await _apiService.post<void>('/logout');

    // Clear local data regardless of API response
    await _apiService.removeAuthToken();
    _userSession.logout();

    return response;
  }

  Future<ApiResponse<User>> getCurrentUser() async {
    return await _apiService.get<User>(
      '/user',
      fromJson: (json) =>
          User.fromJson(json['user'] ?? json), // Sedikit defensive coding
    );
  }

  Future<ApiResponse<void>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    return await _apiService.post<void>(
      '/change-password',
      data: {
        'current_password': currentPassword,
        'new_password': newPassword,
        'new_password_confirmation': newPasswordConfirmation,
      },
    );
  }

  // Check if user is authenticated
  Future<bool> isAuthenticated() async {
    return await _apiService.hasToken();
  }

  // Clear all auth data (for logout)
  Future<void> clearAuthData() async {
    await _apiService.removeAuthToken();
    _userSession.logout();
  }
}

class AuthResponse {
  final User user;
  final String accessToken;
  final String tokenType;

  AuthResponse({
    required this.user,
    required this.accessToken,
    required this.tokenType,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      user: User.fromJson(json['user']),
      // Backend kita kirim 'token', bukan 'access_token'
      accessToken: json['token'] ?? json['access_token'] ?? '',
      // Backend kita tidak kirim 'token_type', jadi kita kasih default 'Bearer'
      tokenType: json['token_type'] ?? 'Bearer',
    );
  }
}
