// lib/models/user_profile.dart
class UserProfile {
  final String name;
  final String email;
  final String? phone;
  final String joinDate;
  final int completedQuizzes;
  final double averageScore;
  final double accuracyRate;
  final String rank;
  final int totalCorrectAnswers;
  final int totalQuestionsAttempted;

  UserProfile({
    required this.name,
    required this.email,
    this.phone,
    required this.joinDate,
    required this.completedQuizzes,
    required this.averageScore,
    required this.accuracyRate,
    required this.rank,
    required this.totalCorrectAnswers,
    required this.totalQuestionsAttempted,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      joinDate: json['joinDate'] ?? '',
      completedQuizzes: json['completedQuizzes'] ?? 0,
      averageScore: (json['averageScore'] ?? 0).toDouble(),
      accuracyRate: (json['accuracyRate'] ?? 0).toDouble(),
      rank: json['rank'] ?? 'Beginner',
      totalCorrectAnswers: json['totalCorrectAnswers'] ?? 0,
      totalQuestionsAttempted: json['totalQuestionsAttempted'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'joinDate': joinDate,
      'completedQuizzes': completedQuizzes,
      'averageScore': averageScore,
      'accuracyRate': accuracyRate,
      'rank': rank,
      'totalCorrectAnswers': totalCorrectAnswers,
      'totalQuestionsAttempted': totalQuestionsAttempted,
    };
  }

  UserProfile copyWith({
    String? name,
    String? email,
    String? phone,
    String? joinDate,
    int? completedQuizzes,
    double? averageScore,
    double? accuracyRate,
    String? rank,
    int? totalCorrectAnswers,
    int? totalQuestionsAttempted,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      joinDate: joinDate ?? this.joinDate,
      completedQuizzes: completedQuizzes ?? this.completedQuizzes,
      averageScore: averageScore ?? this.averageScore,
      accuracyRate: accuracyRate ?? this.accuracyRate,
      rank: rank ?? this.rank,
      totalCorrectAnswers: totalCorrectAnswers ?? this.totalCorrectAnswers,
      totalQuestionsAttempted: totalQuestionsAttempted ?? this.totalQuestionsAttempted,
    );
  }

  @override
  String toString() {
    return 'UserProfile(name: $name, completedQuizzes: $completedQuizzes, averageScore: $averageScore, rank: $rank)';
  }
}