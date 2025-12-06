// lib/models/question.dart
import 'package:iTech/models/quiz.dart';

class Question {
  final int id;
  final int quizId;
  final String questionText;
  final String? pembahasan;
  final List<Answer> answers;
  final Answer? userAnswer;
  final Answer? correctAnswer;

  Question({
    required this.id,
    required this.quizId,
    required this.questionText,
    this.pembahasan,
    required this.answers,
    this.userAnswer,
    this.correctAnswer,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'] ?? 0,
      quizId: json['quiz_id'] ?? 0,
      questionText: json['question_text'] ?? '',
      pembahasan: json['pembahasan'],
      answers: json['options'] != null 
          ? (json['options'] as List).map((item) => Answer.fromJson(item)).toList()
          : [],
      userAnswer: json['user_answer'] != null ? Answer.fromJson(json['user_answer']) : null,
      correctAnswer: json['correct_answer'] != null ? Answer.fromJson(json['correct_answer']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'quiz_id': quizId,
      'question_text': questionText,
      'pembahasan': pembahasan,
      'options': answers.map((answer) => answer.toJson()).toList(),
      'user_answer': userAnswer?.toJson(),
      'correct_answer': correctAnswer?.toJson(),
    };
  }

  Question copyWith({
    int? id,
    int? quizId,
    String? questionText,
    String? pembahasan,
    List<Answer>? answers,
    Answer? userAnswer,
    Answer? correctAnswer,
  }) {
    return Question(
      id: id ?? this.id,
      quizId: quizId ?? this.quizId,
      questionText: questionText ?? this.questionText,
      pembahasan: pembahasan ?? this.pembahasan,
      answers: answers ?? this.answers,
      userAnswer: userAnswer ?? this.userAnswer,
      correctAnswer: correctAnswer ?? this.correctAnswer,
    );
  }

  @override
  String toString() {
    return 'Question(id: $id, questionText: $questionText, answers: ${answers.length})';
  }
}