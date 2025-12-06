

// QuizAnswer model (add this if not exists)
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