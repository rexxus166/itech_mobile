// lib/pages/quiz_result_page.dart
import 'package:flutter/material.dart';
import 'package:iTech/constants/colors.dart';
import 'package:iTech/models/quiz.dart';
import 'package:iTech/models/quiz_attempt.dart';

class QuizResultPage extends StatelessWidget {
  final Quiz quiz;
  final QuizAttempt attempt;

  const QuizResultPage({
    super.key,
    required this.quiz,
    required this.attempt,
  });

  Color get _resultColor {
    final percentage = attempt.score;
    if (percentage >= 80) {
      return Colors.green;
    } else if (percentage >= 60) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }

  String get _resultMessage {
    final percentage = attempt.score;
    if (percentage >= 80) {
      return 'Excellent! 🎉';
    } else if (percentage >= 60) {
      return 'Good Job! 👍';
    } else {
      return 'Keep Trying! 💪';
    }
  }

  String get _resultDescription {
    final percentage = attempt.score;
    if (percentage >= 80) {
      return 'You have mastered this quiz!';
    } else if (percentage >= 60) {
      return 'You did well, but there\'s room for improvement';
    } else {
      return 'Don\'t give up! Practice makes perfect';
    }
  }

  @override
  Widget build(BuildContext context) {
    final percentage = attempt.score;
    final correctAnswers = attempt.correctAnswers;
    final totalQuestions = attempt.totalQuestions;
    final incorrectAnswers = attempt.incorrectAnswers;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 20),
              
              // Back Button
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: Icon(Icons.arrow_back, color: AppColors.text),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Result Icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: _resultColor.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  percentage >= 60 ? Icons.celebration : Icons.auto_awesome,
                  color: _resultColor,
                  size: 50,
                ),
              ),
              
              const SizedBox(height: 30),
              
              // Result Message
              Text(
                _resultMessage,
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              
              const SizedBox(height: 10),
              
              Text(
                _resultDescription,
                style: TextStyle(
                  color: AppColors.text.withOpacity(0.7),
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 40),
              
              // Score Card
              Card(
                color: AppColors.background.withOpacity(0.8),
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Text(
                        'Skor Anda',
                        style: TextStyle(
                          color: AppColors.text.withOpacity(0.7),
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${percentage.toStringAsFixed(1)}%',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '$correctAnswers dari $totalQuestions benar',
                        style: TextStyle(
                          color: AppColors.text.withOpacity(0.7),
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 20),
                      
                      // Progress Circle
                      SizedBox(
                        width: 120,
                        height: 120,
                        child: Stack(
                          children: [
                            CircularProgressIndicator(
                              value: percentage / 100,
                              strokeWidth: 8,
                              backgroundColor: AppColors.text.withOpacity(0.2),
                              color: _resultColor,
                            ),
                            Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '${percentage.toStringAsFixed(0)}%',
                                    style: TextStyle(
                                      color: AppColors.text,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    'Score',
                                    style: TextStyle(
                                      color: AppColors.text.withOpacity(0.7),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 30),
              
              // Stats
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      'Benar',
                      '$correctAnswers',
                      Colors.green,
                      Icons.check_circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      'Salah',
                      '$incorrectAnswers',
                      Colors.red,
                      Icons.cancel,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      'Akurasi',
                      '${(correctAnswers / totalQuestions * 100).toStringAsFixed(0)}%',
                      AppColors.primary,
                      Icons.trending_up,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 30),
              
              // Additional Info
              Card(
                color: AppColors.background.withOpacity(0.8),
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildInfoRow('Quiz', quiz.title),
                      const SizedBox(height: 8),
                      _buildInfoRow('Total Pertanyaan', '$totalQuestions soal'),
                      const SizedBox(height: 8),
                      if (attempt.completedAt != null)
                        _buildInfoRow(
                          'Selesai Pada', 
                          _formatDate(attempt.completedAt!)
                        ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Action Buttons
              Column(
                children: [
                  // SizedBox(
                  //   width: double.infinity,
                  //   child: ElevatedButton(
                  //     onPressed: () {
                  //       Navigator.pushReplacementNamed(
                  //         context, 
                  //         '/quiz',
                  //         arguments: quiz,
                  //       );
                  //     },
                  //     style: ElevatedButton.styleFrom(
                  //       backgroundColor: AppColors.primary,
                  //       padding: const EdgeInsets.symmetric(vertical: 16),
                  //       shape: RoundedRectangleBorder(
                  //         borderRadius: BorderRadius.circular(12),
                  //       ),
                  //     ),
                  //     child: Text(
                  //       'Ulangi Kuis',
                  //       style: TextStyle(
                  //         color: AppColors.text,
                  //         fontSize: 16,
                  //         fontWeight: FontWeight.bold,
                  //       ),
                  //     ),
                  //   ),
                  // ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pushNamedAndRemoveUntil(
                          context, 
                          '/home', 
                          (route) => false
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: BorderSide(color: AppColors.primary),
                      ),
                      child: Text(
                        'Kembali ke Home',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (quiz.questions != null && quiz.questions!.isNotEmpty)
                    TextButton(
                      onPressed: () {
                        _showReviewDialog(context);
                      },
                      child: Text(
                        'Lihat Review Jawaban',
                        style: TextStyle(
                          color: AppColors.secondary,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color, IconData icon) {
    return Card(
      color: AppColors.background.withOpacity(0.8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                color: AppColors.text.withOpacity(0.7),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: AppColors.text.withOpacity(0.7),
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: AppColors.text,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  void _showReviewDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: AppColors.background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Review Jawaban',
                    style: TextStyle(
                      color: AppColors.text,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: AppColors.text),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Detail jawaban untuk setiap pertanyaan:',
                style: TextStyle(
                  color: AppColors.text.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 400,
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: quiz.questions!.length,
                  itemBuilder: (context, index) {
                    final question = quiz.questions![index];
                    final isCorrect = question.isAnsweredCorrectly;
                    
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      color: AppColors.background.withOpacity(0.8),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: isCorrect ? Colors.green.withOpacity(0.2) : Colors.red.withOpacity(0.2),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    isCorrect ? Icons.check : Icons.close,
                                    color: isCorrect ? Colors.green : Colors.red,
                                    size: 16,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Pertanyaan ${index + 1}',
                                  style: TextStyle(
                                    color: AppColors.text,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              question.questionText,
                              style: TextStyle(
                                color: AppColors.text,
                              ),
                            ),
                            const SizedBox(height: 8),
                            if (question.userAnswer != null) ...[
                              Text(
                                'Jawaban Anda: ${question.userAnswer!.answerText}',
                                style: TextStyle(
                                  color: isCorrect ? Colors.green : Colors.red,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                            if (question.correctAnswer != null && !isCorrect) ...[
                              Text(
                                'Jawaban Benar: ${question.correctAnswer!.answerText}',
                                style: TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                            if (question.pembahasan != null) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.secondary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'Pembahasan: ${question.pembahasan!}',
                                  style: TextStyle(
                                    color: AppColors.secondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}