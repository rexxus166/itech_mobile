// lib/services/profile_service.dart
import 'package:iTech/models/api_response.dart';
import 'package:iTech/models/user.dart';
import 'package:iTech/services/api_service.dart';

class ProfileService {
  final ApiService _apiService = ApiService();

  Future<ApiResponse<User>> getProfile() async {
    return await _apiService.get<User>(
      '/profile',
      fromJson: (json) => User.fromJson(json),
    );
  }

  Future<ApiResponse<User>> updateProfile({
    String? name,
    String? email,
    String? phone,
  }) async {
    return await _apiService.put<User>(
      '/profile',
      data: {
        if (name != null) 'name': name,
        if (email != null) 'email': email,
        if (phone != null) 'phone': phone,
      },
      fromJson: (json) => User.fromJson(json['data'] ?? json),
    );
  }

  Future<ApiResponse<User>> getStatistics() async {
    return await _apiService.get<User>(
      '/profile/statistics',
      fromJson: (json) => User.fromJson(json),
    );
  }

  Future<ApiResponse<void>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    return await _apiService.post<void>(
      '/profile/change-password',
      data: {
        'current_password': currentPassword,
        'new_password': newPassword,
        'new_password_confirmation': newPasswordConfirmation,
      },
    );
  }
}