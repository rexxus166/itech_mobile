// lib/models/answer.dart
class Answer {
  final int id;
  final int questionId;
  final String answerText;
  final String option;
  final bool isCorrect;

  Answer({
    required this.id,
    required this.questionId,
    required this.answerText,
    required this.option,
    required this.isCorrect,
  });

  factory Answer.fromJson(Map<String, dynamic> json) {
    return Answer(
      id: json['id'] ?? 0,
      questionId: json['question_id'] ?? 0,
      answerText: json['text'] ?? json['answer_text'] ?? '',
      option: json['option'] ?? '',
      isCorrect: json['is_correct'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'question_id': questionId,
      'answer_text': answerText,
      'option': option,
      'is_correct': isCorrect,
    };
  }

  Answer copyWith({
    int? id,
    int? questionId,
    String? answerText,
    String? option,
    bool? isCorrect,
  }) {
    return Answer(
      id: id ?? this.id,
      questionId: questionId ?? this.questionId,
      answerText: answerText ?? this.answerText,
      option: option ?? this.option,
      isCorrect: isCorrect ?? this.isCorrect,
    );
  }

  @override
  String toString() {
    return 'Answer(id: $id, option: $option, isCorrect: $isCorrect)';
  }
}