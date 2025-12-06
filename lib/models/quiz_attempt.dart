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
    double parseScore(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      if (value is double) return value.toInt();
      return 0;
    }

    DateTime _parseDate(String dateString) {
      try {
        return DateTime.parse(dateString);
      } catch (_) {
        return DateTime.now();
      }
    }

    return QuizAttempt(
      id: parseInt(json['id']),
      quizId: parseInt(json['quiz_id']),
      quizTitle: json['quiz_title'],
      score: parseScore(json['score']),
      correctAnswers: parseInt(
        json['correct_answers'] ?? json['correct_answers_count'],
      ),
      incorrectAnswers: parseInt(
        json['incorrect_answers'] ?? json['incorrect_answers_count'],
      ),
      completedAt: json['completed_at'] != null
          ? _parseDate(json['completed_at'])
          : null,
      createdAt: _parseDate(json['created_at'] ?? DateTime.now().toString()),
    );
  }

  // UPDATE: Menangani respon full object dari Laravel
  factory QuizAttempt.fromSubmitJson(Map<String, dynamic> json) {
    double parseScore(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      if (value is double) return value.toInt();
      return 0;
    }

    return QuizAttempt(
      // Laravel mengirim 'id' (primary key)
      id: parseInt(json['id'] ?? json['attempt_id']),

      quizId: parseInt(json['quiz_id']),

      score: parseScore(json['score']),

      // Update: Cek key 'correct_answers_count' (nama kolom database)
      correctAnswers: parseInt(
        json['correct_answers_count'] ??
            json['correct_answers'] ??
            json['correct'],
      ),

      // Update: Cek key 'incorrect_answers_count' (nama kolom database)
      incorrectAnswers: parseInt(
        json['incorrect_answers_count'] ??
            json['incorrect_answers'] ??
            json['incorrect'],
      ),

      completedAt: json['completed_at'] != null
          ? DateTime.tryParse(json['completed_at'])
          : DateTime.now(),
      createdAt: DateTime.now(),
    );
  }

  // === GETTER PENTING (Wajib ada biar gak error getter not defined) ===

  int get totalQuestions => correctAnswers + incorrectAnswers;

  double get accuracy =>
      totalQuestions > 0 ? (correctAnswers / totalQuestions) * 100 : 0;

  bool get isCompleted => completedAt != null;

  @override
  String toString() {
    return 'QuizAttempt(score: $score, correct: $correctAnswers/$totalQuestions)';
  }
}
