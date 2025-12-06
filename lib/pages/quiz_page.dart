// lib/pages/quiz_page.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:iTech/constants/colors.dart';
import 'package:iTech/models/api_response.dart';
import 'package:iTech/models/quiz.dart';
import 'package:iTech/services/quiz_service.dart';

class QuizPage extends StatefulWidget {
  final Quiz quiz;

  const QuizPage({super.key, required this.quiz});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  final QuizService _quizService = QuizService();

  int _currentQuestionIndex = 0;
  final List<QuizAnswer> _userAnswers = [];
  int _timeRemaining = 120;
  late Timer _timer;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeRemaining > 0) {
        setState(() {
          _timeRemaining--;
        });
      } else {
        _timer.cancel();
        _submitQuiz();
      }
    });
  }

  void _answerQuestion(int questionId, int answerId) {
    setState(() {
      // Remove existing answer for this question if any
      _userAnswers.removeWhere((answer) => answer.questionId == questionId);

      // Add new answer
      _userAnswers.add(QuizAnswer(questionId: questionId, answerId: answerId));
    });
  }

  void _nextQuestion() {
    if (_currentQuestionIndex < widget.quiz.questions!.length - 1) {
      setState(() {
        _currentQuestionIndex++;
      });
    } else {
      _submitQuiz();
    }
  }

  void _previousQuestion() {
    if (_currentQuestionIndex > 0) {
      setState(() {
        _currentQuestionIndex--;
      });
    }
  }

  Future<void> _submitQuiz() async {
    if (_isSubmitting) return;

    setState(() {
      _isSubmitting = true;
    });

    _timer.cancel(); // Stop the timer

    try {
      // 🔍 Debugging print
      print('🟢 Submit quiz started');
      print('Quiz ID: ${widget.quiz.id}');
      print('Attempt ID: ${widget.quiz.attemptId}');
      print('User Answers: $_userAnswers');

      final response = await _quizService.submitQuiz(
        quizId: widget.quiz.id,
        answers: _userAnswers,
      );

      print('🟢 Response received: ${response.toString()}');

      if (response.success && response.data != null) {
        Navigator.pushReplacementNamed(
          context,
          '/quiz-result',
          arguments: {'quiz': widget.quiz, 'attempt': response.data!},
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text('Gagal mengirim kuis: ${response.message}'),
          ),
        );
        setState(() {
          _isSubmitting = false;
        });
      }
    } catch (e, stackTrace) {
      print('❌ Error submitting quiz: $e');
      print('❌ StackTrace: $stackTrace');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: Colors.red, content: Text('Error: $e')),
      );
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  int get _answeredQuestions {
    return _userAnswers.length;
  }

  double get _progress {
    return (_currentQuestionIndex + 1) / widget.quiz.questions!.length;
  }

  String get _formattedTime {
    final minutes = _timeRemaining ~/ 60;
    final seconds = _timeRemaining % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  bool get _isLastQuestion {
    return _currentQuestionIndex == widget.quiz.questions!.length - 1;
  }

  bool get _isFirstQuestion {
    return _currentQuestionIndex == 0;
  }

  Answer? _getSelectedAnswerForCurrentQuestion() {
    final currentQuestion = widget.quiz.questions![_currentQuestionIndex];
    final userAnswer = _userAnswers.firstWhere(
      (answer) => answer.questionId == currentQuestion.id,
      orElse: () => QuizAnswer(questionId: -1, answerId: -1),
    );

    if (userAnswer.questionId != -1) {
      return currentQuestion.options.firstWhere(
        (option) => option.id == userAnswer.answerId,
        orElse: () =>
            Answer(id: -1, answerText: '', option: '', isCorrect: false),
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.quiz.questions == null || widget.quiz.questions!.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                color: AppColors.text.withOpacity(0.5),
                size: 64,
              ),
              const SizedBox(height: 16),
              Text(
                'Tidak ada pertanyaan',
                style: TextStyle(color: AppColors.text, fontSize: 18),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Kembali'),
              ),
            ],
          ),
        ),
      );
    }

    final currentQuestion = widget.quiz.questions![_currentQuestionIndex];
    final selectedAnswer = _getSelectedAnswerForCurrentQuestion();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.text),
          onPressed: _isSubmitting
              ? null
              : () {
                  _showExitDialog();
                },
        ),
        title: Text(
          widget.quiz.title,
          style: TextStyle(
            color: AppColors.text,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          // Progress Bar and Info
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Progress Bar
                LinearProgressIndicator(
                  value: _progress,
                  backgroundColor: AppColors.text.withOpacity(0.2),
                  color: AppColors.primary,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 12),

                // Info Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Pertanyaan ${_currentQuestionIndex + 1}/${widget.quiz.questions!.length}',
                      style: TextStyle(
                        color: AppColors.text.withOpacity(0.7),
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      'Terjawab: $_answeredQuestions/${widget.quiz.questions!.length}',
                      style: TextStyle(
                        color: AppColors.text.withOpacity(0.7),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Timer
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: _timeRemaining <= 30
                  ? Colors.red.withOpacity(0.1)
                  : AppColors.primary.withOpacity(0.1),
              border: Border(
                top: BorderSide(color: AppColors.text.withOpacity(0.1)),
                bottom: BorderSide(color: AppColors.text.withOpacity(0.1)),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.timer,
                  color: _timeRemaining <= 30 ? Colors.red : AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  _formattedTime,
                  style: TextStyle(
                    color: _timeRemaining <= 30
                        ? Colors.red
                        : AppColors.primary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (_timeRemaining <= 30) ...[
                  const SizedBox(width: 8),
                  Text(
                    'Waktu hampir habis!',
                    style: TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ],
              ],
            ),
          ),

          // Question Card
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Question
                  Card(
                    color: AppColors.background.withOpacity(0.8),
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Text(
                            currentQuestion.questionText,
                            style: TextStyle(
                              color: AppColors.text,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              height: 1.4,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          if (currentQuestion.pembahasan != null) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.secondary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: AppColors.secondary.withOpacity(0.2),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.lightbulb_outline,
                                    color: AppColors.secondary,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Tips: ${currentQuestion.pembahasan!}',
                                      style: TextStyle(
                                        color: AppColors.secondary,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Options
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: currentQuestion.options.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final option = currentQuestion.options[index];
                      final isSelected = selectedAnswer?.id == option.id;

                      return _buildOptionButton(option, isSelected);
                    },
                  ),

                  const SizedBox(height: 20),

                  // Navigation Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _isFirstQuestion || _isSubmitting
                              ? null
                              : _previousQuestion,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            side: BorderSide(
                              color: _isFirstQuestion || _isSubmitting
                                  ? AppColors.text.withOpacity(0.3)
                                  : AppColors.primary,
                            ),
                          ),
                          child: Text(
                            'Sebelumnya',
                            style: TextStyle(
                              color: _isFirstQuestion || _isSubmitting
                                  ? AppColors.text.withOpacity(0.3)
                                  : AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _isSubmitting
                              ? null
                              : () {
                                  if (_isLastQuestion) {
                                    _submitQuiz();
                                  } else {
                                    _nextQuestion();
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _isLastQuestion
                                ? (_userAnswers.length ==
                                          widget.quiz.questions!.length
                                      ? Colors.green
                                      : AppColors.primary)
                                : AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _isSubmitting
                              ? SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : Text(
                                  _isLastQuestion
                                      ? (_userAnswers.length ==
                                                widget.quiz.questions!.length
                                            ? 'Selesai'
                                            : 'Selesai (${widget.quiz.questions!.length - _userAnswers.length} belum dijawab)')
                                      : 'Selanjutnya',
                                  style: TextStyle(
                                    color: AppColors.text,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionButton(Answer option, bool isSelected) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isSubmitting
            ? null
            : () {
                _answerQuestion(
                  widget.quiz.questions![_currentQuestionIndex].id,
                  option.id,
                );
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected
              ? AppColors.primary.withOpacity(0.2)
              : AppColors.background.withOpacity(0.8),
          foregroundColor: AppColors.text,
          elevation: isSelected ? 4 : 2,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: isSelected
                  ? AppColors.primary
                  : AppColors.primary.withOpacity(0.3),
              width: isSelected ? 2 : 1,
            ),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.text.withOpacity(0.5),
                ),
                color: isSelected ? AppColors.primary : Colors.transparent,
              ),
              child: isSelected
                  ? Icon(Icons.check, color: AppColors.text, size: 16)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '${option.option}. ${option.answerText}',
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showExitDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.background,
        title: Text('Keluar Kuis?', style: TextStyle(color: AppColors.text)),
        content: Text(
          'Progress kuis akan hilang jika Anda keluar sekarang. '
          'Anda telah menjawab $_answeredQuestions dari ${widget.quiz.questions!.length} pertanyaan.',
          style: TextStyle(color: AppColors.text.withOpacity(0.7)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Lanjutkan',
              style: TextStyle(color: AppColors.primary),
            ),
          ),
          TextButton(
            onPressed: () {
              _timer.cancel();
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Go back
            },
            child: Text('Keluar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
