// lib/models/api_response.dart
import 'package:iTech/models/user.dart';

class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;
  final dynamic errors;

  ApiResponse({
    required this.success,
    required this.message,
    required this.data,
    this.errors,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromJson,
  ) {
    T? data;
    
    if (fromJson != null && json['data'] != null) {
      try {
        data = fromJson(json['data']);
      } catch (e) {
        print('Error parsing data: $e');
      }
    } else {
      data = json['data'] as T?;
    }

    return ApiResponse<T>(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: data,
      errors: json['errors'],
    );
  }

  @override
  String toString() {
    return 'ApiResponse(success: $success, message: $message, data: $data)';
  }
}

// Untuk login/register response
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
      accessToken: json['access_token'],
      tokenType: json['token_type'],
    );
  }
}

// Untuk submit answer
class QuizAnswer {
  final int questionId;
  final int answerId;

  QuizAnswer({
    required this.questionId,
    required this.answerId,
  });

  Map<String, dynamic> toJson() {
    return {
      'question_id': questionId,
      'answer_id': answerId,
    };
  }
}

// Category model
class Category {
  final String id;
  final String name;
  final String icon;
  final String color;
  final int quizCount;

  Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.quizCount,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      icon: json['icon'] ?? '',
      color: json['color'] ?? '#4F46E5',
      quizCount: json['quiz_count'] ?? 0,
    );
  }
}