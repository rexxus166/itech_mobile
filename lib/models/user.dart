// lib/models/user.dart
class User {
  final int id;
  final String name;
  final String email;
  final String? googleId;
  final String? phone;
  final DateTime createdAt;
  final DateTime? updatedAt;

  // Profile data
  final String? joinDate;
  final int? completedQuizzes;
  final double? averageScore;
  final double? accuracyRate;
  final String? rank;
  final int? totalCorrectAnswers;
  final int? totalQuestionsAttempted;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.googleId,
    this.phone,
    required this.createdAt,
    this.updatedAt,
    this.joinDate,
    this.completedQuizzes,
    this.averageScore,
    this.accuracyRate,
    this.rank,
    this.totalCorrectAnswers,
    this.totalQuestionsAttempted,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      googleId: json['google_id'],
      phone: json['phone'],
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toString()),
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
      // Profile data
      joinDate: json['joinDate'],
      completedQuizzes: json['completedQuizzes'],
      averageScore: json['averageScore'] != null ? (json['averageScore'] as num).toDouble() : null,
      accuracyRate: json['accuracyRate'] != null ? (json['accuracyRate'] as num).toDouble() : null,
      rank: json['rank'],
      totalCorrectAnswers: json['totalCorrectAnswers'],
      totalQuestionsAttempted: json['totalQuestionsAttempted'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'google_id': googleId,
      'phone': phone,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  // Helper untuk cek apakah user sudah punya data profile
  bool get hasProfileData => completedQuizzes != null;

  @override
  String toString() {
    return 'User(id: $id, name: $name, email: $email)';
  }
}