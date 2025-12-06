// lib/models/user_stats.dart
class UserStats {
  final int completedQuizzes;
  final double averageScore;
  final double bestScore;
  final double worstScore;
  final int totalCorrectAnswers;
  final int totalQuestionsAttempted;
  final double accuracyRate;
  final String rank;

  UserStats({
    required this.completedQuizzes,
    required this.averageScore,
    required this.bestScore,
    required this.worstScore,
    required this.totalCorrectAnswers,
    required this.totalQuestionsAttempted,
    required this.accuracyRate,
    required this.rank,
  });

  factory UserStats.fromJson(Map<String, dynamic> json) {
    return UserStats(
      completedQuizzes: json['completed_quizzes'] ?? 0,
      averageScore: (json['average_score'] ?? 0).toDouble(),
      bestScore: (json['best_score'] ?? 0).toDouble(),
      worstScore: (json['worst_score'] ?? 0).toDouble(),
      totalCorrectAnswers: json['total_correct_answers'] ?? 0,
      totalQuestionsAttempted: json['total_questions_attempted'] ?? 0,
      accuracyRate: (json['accuracy_rate'] ?? 0).toDouble(),
      rank: json['rank'] ?? 'Beginner',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'completed_quizzes': completedQuizzes,
      'average_score': averageScore,
      'best_score': bestScore,
      'worst_score': worstScore,
      'total_correct_answers': totalCorrectAnswers,
      'total_questions_attempted': totalQuestionsAttempted,
      'accuracy_rate': accuracyRate,
      'rank': rank,
    };
  }

  @override
  String toString() {
    return 'UserStats(completedQuizzes: $completedQuizzes, averageScore: $averageScore, accuracyRate: $accuracyRate%)';
  }
}