// lib/models/quiz.dart
import 'package:html_unescape/html_unescape.dart';

class Quiz {
  final int id;
  final String title;
  final String description;
  final DateTime date;
  final String? pembahasan;
  final int questionCount;
  final bool completed;
  final double score;
  final int attemptCount;
  final DateTime? lastAttempt;
  final double? bestScore;
  final double? averageScore;

  // Questions (hanya ada ketika start quiz)
  final List<Question>? questions;
  final int? attemptId;

  Quiz({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    this.pembahasan,
    required this.questionCount,
    required this.completed,
    required this.score,
    required this.attemptCount,
    this.lastAttempt,
    this.bestScore,
    this.averageScore,
    this.questions,
    this.attemptId,
  });

  factory Quiz.fromJson(Map<String, dynamic> json) {
    int parseQuestionCount(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    double parseScore(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    int parseAttemptCount(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    String sanitizeHtml(String? htmlText) {
      if (htmlText == null) return '';
      final unescape = HtmlUnescape();
      String decoded = unescape.convert(htmlText);
      String cleanText = decoded.replaceAll(RegExp(r'<[^>]*>'), '');
      cleanText = cleanText.replaceAll(RegExp(r'\s+'), ' ').trim();
      return cleanText;
    }

    // Handle nested structure
    if (json.containsKey('quiz') && json['quiz'] is Map) {
      final quizData = json['quiz'];
      return Quiz(
        id: quizData['id'] ?? 0,
        title: sanitizeHtml(quizData['title'] ?? ''),
        description: sanitizeHtml(quizData['description'] ?? ''),
        date: _parseDate(quizData['date'] ?? DateTime.now().toString()),
        pembahasan: sanitizeHtml(quizData['pembahasan']),
        questionCount: parseQuestionCount(quizData['question_count']),
        completed: json['completed'] ?? false,
        score: parseScore(json['score']),
        attemptCount: parseAttemptCount(json['attempt_count']),
        lastAttempt: json['last_attempt'] != null
            ? _parseDate(json['last_attempt'])
            : null,
        bestScore: json['best_score'] != null
            ? parseScore(json['best_score'])
            : null,
        averageScore: json['average_score'] != null
            ? parseScore(json['average_score'])
            : null,
        questions: json['questions'] != null
            ? (json['questions'] as List)
                  .map((q) => Question.fromJson(q))
                  .toList()
            : null,
        attemptId: json['attempt_id'],
      );
    }

    // Handle flat structure
    return Quiz(
      id: json['id'] ?? 0,
      title: sanitizeHtml(json['title'] ?? ''),
      description: sanitizeHtml(json['description'] ?? ''),
      date: _parseDate(json['date'] ?? DateTime.now().toString()),
      pembahasan: sanitizeHtml(json['pembahasan']),
      questionCount: parseQuestionCount(json['question_count']),
      completed: json['completed'] ?? false,
      score: parseScore(json['score']),
      attemptCount: parseAttemptCount(json['attempt_count']),
      lastAttempt: json['last_attempt'] != null
          ? _parseDate(json['last_attempt'])
          : null,
      bestScore: json['best_score'] != null
          ? parseScore(json['best_score'])
          : null,
      averageScore: json['average_score'] != null
          ? parseScore(json['average_score'])
          : null,
      questions: json['questions'] != null
          ? (json['questions'] as List)
                .map((q) => Question.fromJson(q))
                .toList()
          : null,
      attemptId: json['attempt_id'],
    );
  }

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
            return DateTime(
              year,
              month,
              day,
              int.parse(timeParts[0]),
              int.parse(timeParts[1]),
            );
          }
          return DateTime(year, month, day);
        }
      } catch (e) {
        print('Failed to parse date: $dateString');
      }
      return DateTime.now();
    }
  }

  static int _parseMonth(String month) {
    const months = {
      'Jan': 1,
      'Feb': 2,
      'Mar': 3,
      'Apr': 4,
      'May': 5,
      'Jun': 6,
      'Jul': 7,
      'Aug': 8,
      'Sep': 9,
      'Oct': 10,
      'Nov': 11,
      'Dec': 12,
    };
    return months[month] ?? 1;
  }

  factory Quiz.fromResultJson(Map<String, dynamic> json) {
    double parseScore(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    String sanitizeHtml(String? htmlText) {
      if (htmlText == null) return '';
      final unescape = HtmlUnescape();
      String decoded = unescape.convert(htmlText);
      String cleanText = decoded.replaceAll(RegExp(r'<[^>]*>'), '');
      return cleanText.replaceAll(RegExp(r'\s+'), ' ').trim();
    }

    final quizData = json['quiz'] ?? {};
    final attemptData = json['attempt'] ?? {};

    return Quiz(
      id: quizData['id'] ?? 0,
      title: sanitizeHtml(quizData['title'] ?? ''),
      description: sanitizeHtml(quizData['description'] ?? ''),
      date: DateTime.parse(quizData['date'] ?? DateTime.now().toString()),
      pembahasan: sanitizeHtml(quizData['pembahasan']),
      questionCount: (json['questions'] as List?)?.length ?? 0,
      completed: true,
      score: parseScore(attemptData['score']),
      attemptCount: 1,
      questions: (json['questions'] as List?)
          ?.map((q) => Question.fromJson(q))
          .toList(),
    );
  }

  bool get isStarted => attemptId != null;
  bool get hasQuestions => questions != null && questions!.isNotEmpty;
}

class Question {
  final int id;
  final String questionText;
  final String? pembahasan;
  final List<Answer> options;
  final Answer? userAnswer;
  final Answer? correctAnswer;

  Question({
    required this.id,
    required this.questionText,
    this.pembahasan,
    required this.options,
    this.userAnswer,
    this.correctAnswer,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    String sanitizeHtml(String? htmlText) {
      if (htmlText == null) return '';
      final unescape = HtmlUnescape();
      String decoded = unescape.convert(htmlText);
      String cleanText = decoded.replaceAll(RegExp(r'<[^>]*>'), '');
      return cleanText.replaceAll(RegExp(r'\s+'), ' ').trim();
    }

    // === PERBAIKAN DI SINI (Handle 'options' ATAU 'answers') ===
    var optionsList = json['options'] ?? json['answers'];
    if (optionsList == null) optionsList = [];

    return Question(
      id: json['id'] ?? 0,
      questionText: sanitizeHtml(json['question_text'] ?? ''),
      pembahasan: sanitizeHtml(json['pembahasan']),
      options: (optionsList as List)
          .map((item) => Answer.fromJson(item))
          .toList(),
      userAnswer: json['user_answer'] != null
          ? Answer.fromJson(json['user_answer'])
          : null,
      correctAnswer: json['correct_answer'] != null
          ? Answer.fromJson(json['correct_answer'])
          : null,
    );
  }

  bool get isAnsweredCorrectly => userAnswer?.isCorrect == true;
  bool get isAnswered => userAnswer != null;
}

class Answer {
  final int id;
  final String answerText;
  final String option;
  final bool isCorrect;

  Answer({
    required this.id,
    required this.answerText,
    required this.option,
    required this.isCorrect,
  });

  factory Answer.fromJson(Map<String, dynamic> json) {
    String sanitizeHtml(String? htmlText) {
      if (htmlText == null) return '';
      final unescape = HtmlUnescape();
      String decoded = unescape.convert(htmlText);
      String cleanText = decoded.replaceAll(RegExp(r'<[^>]*>'), '');
      return cleanText.replaceAll(RegExp(r'\s+'), ' ').trim();
    }

    // Konversi is_correct dari string/int '1'/'0' ke boolean jika perlu
    bool parseBool(dynamic val) {
      if (val is bool) return val;
      if (val is int) return val == 1;
      if (val is String) return val == '1' || val == 'true';
      return false;
    }

    return Answer(
      id: json['id'] ?? 0,
      answerText: sanitizeHtml(json['text'] ?? json['answer_text'] ?? ''),
      option: json['option'] ?? '',
      isCorrect: parseBool(json['is_correct']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'answer_text': answerText,
      'option': option,
      'is_correct': isCorrect,
    };
  }
}
