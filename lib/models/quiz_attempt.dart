// lib/models/quiz_attempt.dart
class QuizAttempt {
  final int id;
  final int quizId;
  final String? quizTitle;
  final double score;
  final int correctAnswers;
  final int incorrectAnswers;
  final DateTime? completedAt;
  final DateTime createdAt;

  QuizAttempt({
    required this.id,
    required this.quizId,
    this.quizTitle,
    required this.score,
    required this.correctAnswers,
    required this.incorrectAnswers,
    this.completedAt,
    required this.createdAt,
  });

  factory QuizAttempt.fromJson(Map<String, dynamic> json) {
    // Helper function to parse score
    double parseScore(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    // Helper function to parse integer values
    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      if (value is double) return value.toInt();
      return 0;
    }

    return QuizAttempt(
      id: parseInt(json['id']),
      quizId: parseInt(json['quiz_id']),
      quizTitle: json['quiz_title'],
      score: parseScore(json['score']),
      correctAnswers: parseInt(json['correct_answers'] ?? json['correct_answers_count']),
      incorrectAnswers: parseInt(json['incorrect_answers'] ?? json['incorrect_answers_count']),
      completedAt: json['completed_at'] != null ? _parseDate(json['completed_at']) : null,
      createdAt: _parseDate(json['created_at'] ?? DateTime.now().toString()),
    );
  }

  // Untuk submit response
  factory QuizAttempt.fromSubmitJson(Map<String, dynamic> json) {
    // Helper function to parse score
    double parseScore(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    // Helper function to parse integer values
    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      if (value is double) return value.toInt();
      return 0;
    }

    return QuizAttempt(
      id: parseInt(json['attempt_id']),
      quizId: parseInt(json['quiz_id']),
      score: parseScore(json['score']),
      correctAnswers: parseInt(json['correct_answers']),
      incorrectAnswers: parseInt(json['incorrect_answers']),
      completedAt: json['completion_time'] != null ? _parseDate(json['completion_time']) : DateTime.now(),
      createdAt: DateTime.now(),
    );
  }

  // Helper method untuk parse tanggal (sama seperti di Quiz)
  static DateTime _parseDate(String dateString) {
    try {
      return DateTime.parse(dateString);
    } catch (e) {
      try {
        final parts = dateString.split(' ');
        if (parts.length >= 3) {
          final day = int.parse(parts[0]);
          final month = _parseMonth(parts[1]);
          final year = int.parse(parts[2]);
          
          if (parts.length > 3) {
            final timeParts = parts[3].split(':');
            final hour = int.parse(timeParts[0]);
            final minute = int.parse(timeParts[1]);
            return DateTime(year, month, day, hour, minute);
          }
          
          return DateTime(year, month, day);
        }
      } catch (e) {
        print('Failed to parse date in QuizAttempt: $dateString, error: $e');
      }
      
      return DateTime.now();
    }
  }

  static int _parseMonth(String month) {
    const months = {
      'Jan': 1, 'Feb': 2, 'Mar': 3, 'Apr': 4, 'May': 5, 'Jun': 6,
      'Jul': 7, 'Aug': 8, 'Sep': 9, 'Oct': 10, 'Nov': 11, 'Dec': 12
    };
    return months[month] ?? 1;
  }

  // Helper methods
  int get totalQuestions => correctAnswers + incorrectAnswers;
  double get accuracy => totalQuestions > 0 ? (correctAnswers / totalQuestions) * 100 : 0;
  bool get isCompleted => completedAt != null;

  @override
  String toString() {
    return 'QuizAttempt(score: $score, correct: $correctAnswers/$totalQuestions)';
  }
}