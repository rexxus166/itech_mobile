// lib/pages/quiz_history_page.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:iTech/constants/colors.dart';
import 'package:iTech/models/quiz.dart';
import 'package:iTech/models/quiz_attempt.dart';
import 'package:iTech/services/quiz_service.dart';
class QuizHistoryPage extends StatefulWidget {
  const QuizHistoryPage({super.key});

  @override
  State<QuizHistoryPage> createState() => _QuizHistoryPageState();
}

class _QuizHistoryPageState extends State<QuizHistoryPage> {
  final QuizService _quizService = QuizService();
  
  List<QuizAttempt> _attempts = [];
  bool _isLoading = true;
  String _selectedFilter = 'all'; // all, passed, failed

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final response = await _quizService.getQuizHistory();
    
    if (response.success && response.data != null) {
      setState(() {
        _attempts = response.data!;
        _isLoading = false;
      });
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text('Gagal memuat riwayat: ${response.message}'),
          ),
        );
      }
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _refreshHistory() async {
    setState(() {
      _isLoading = true;
    });
    await _loadHistory();
  }

  List<QuizAttempt> get _filteredAttempts {
    switch (_selectedFilter) {
      case 'passed':
        return _attempts.where((attempt) => attempt.score >= 60).toList();
      case 'failed':
        return _attempts.where((attempt) => attempt.score < 60).toList();
      default:
        return _attempts;
    }
  }

  void _showAttemptDetails(QuizAttempt attempt) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _buildAttemptDetails(attempt),
    );
  }

  Color _getScoreColor(double score) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.orange;
    return Colors.red;
  }

  String _getScoreStatus(double score) {
    if (score >= 80) return 'Sangat Baik';
    if (score >= 60) return 'Cukup';
    return 'Perlu Perbaikan';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          'Riwayat Kuis',
          style: TextStyle(
            color: AppColors.text,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: Icon(Icons.filter_list, color: AppColors.text),
            onSelected: (value) {
              setState(() {
                _selectedFilter = value;
              });
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'all',
                child: Row(
                  children: [
                    Icon(Icons.all_inclusive, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Text('Semua'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'passed',
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green),
                    const SizedBox(width: 8),
                    Text('Lulus'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'failed',
                child: Row(
                  children: [
                    Icon(Icons.cancel, color: Colors.red),
                    const SizedBox(width: 8),
                    Text('Tidak Lulus'),
                  ],
                ),
              ),
            ],
          ),
          IconButton(
            icon: Icon(Icons.refresh, color: AppColors.text),
            onPressed: _isLoading ? null : _refreshHistory,
          ),
        ],
      ),
      body: Column(
        children: [
          // Stats Summary
          if (!_isLoading && _attempts.isNotEmpty)
            _buildStatsSummary(),

          // Attempts Count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_filteredAttempts.length} Attempt Ditemukan',
                  style: TextStyle(
                    color: AppColors.text.withOpacity(0.7),
                    fontSize: 14,
                  ),
                ),
                if (_selectedFilter != 'all')
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _selectedFilter = 'all';
                      });
                    },
                    child: Text(
                      'Tampilkan Semua',
                      style: TextStyle(color: AppColors.primary),
                    ),
                  ),
              ],
            ),
          ),

          // Attempts List
          Expanded(
            child: _isLoading
                ? _buildLoadingState()
                : _filteredAttempts.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                        onRefresh: _refreshHistory,
                        backgroundColor: AppColors.background,
                        color: AppColors.primary,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _filteredAttempts.length,
                          itemBuilder: (context, index) {
                            final attempt = _filteredAttempts[index];
                            return _buildAttemptCard(attempt);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSummary() {
    final totalAttempts = _attempts.length;
    final passedAttempts = _attempts.where((a) => a.score >= 60).length;
    final averageScore = totalAttempts > 0 
        ? _attempts.map((a) => a.score).reduce((a, b) => a + b) / totalAttempts 
        : 0;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            Icons.quiz,
            'Total Attempt',
            totalAttempts.toString(),
          ),
          _buildStatItem(
            Icons.check_circle,
            'Lulus',
            '$passedAttempts',
          ),
          _buildStatItem(
            Icons.trending_up,
            'Rata-rata',
            '${averageScore.toStringAsFixed(1)}%',
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: AppColors.text,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: AppColors.text.withOpacity(0.6),
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  Widget _buildAttemptCard(QuizAttempt attempt) {
    final scoreColor = _getScoreColor(attempt.score);
    final scoreStatus = _getScoreStatus(attempt.score);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: AppColors.background.withOpacity(0.8),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () => _showAttemptDetails(attempt),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Score Circle
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: scoreColor.withOpacity(0.2),
                  shape: BoxShape.circle,
                  border: Border.all(color: scoreColor.withOpacity(0.5)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${attempt.score.toStringAsFixed(0)}%',
                      style: TextStyle(
                        color: scoreColor,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      scoreStatus,
                      style: TextStyle(
                        color: scoreColor,
                        fontSize: 8,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),

              // Attempt Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      attempt.quizTitle ?? 'Quiz ${attempt.quizId}',
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _buildAttemptBadge(
                          '${attempt.correctAnswers} Benar',
                          Colors.green,
                        ),
                        const SizedBox(width: 8),
                        _buildAttemptBadge(
                          '${attempt.incorrectAnswers} Salah',
                          Colors.red,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (attempt.completedAt != null)
                      Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            color: AppColors.text.withOpacity(0.5),
                            size: 12,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatDate(attempt.completedAt!),
                            style: TextStyle(
                              color: AppColors.text.withOpacity(0.5),
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),

              // Status Icon
              Icon(
                attempt.score >= 60 ? Icons.check_circle : Icons.cancel,
                color: attempt.score >= 60 ? Colors.green : Colors.red,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAttemptBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: AppColors.primary),
          const SizedBox(height: 16),
          Text(
            'Memuat riwayat...',
            style: TextStyle(
              color: AppColors.text.withOpacity(0.7),
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history_outlined,
            color: AppColors.text.withOpacity(0.3),
            size: 80,
          ),
          const SizedBox(height: 16),
          Text(
            'Belum ada riwayat kuis',
            style: TextStyle(
              color: AppColors.text.withOpacity(0.7),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Selesaikan beberapa kuis untuk melihat riwayat',
            style: TextStyle(
              color: AppColors.text.withOpacity(0.5),
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Kembali ke halaman kuis
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Coba Kuis',
              style: TextStyle(color: AppColors.text),
            ),
          ),
        ],
      ),
    );
  }
void _showQuizResult(int quizId, QuizAttempt attempt) async {
  // Show loading
  if (mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Memuat detail hasil...'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  final response = await _quizService.getQuizResult(quizId);
  
  if (response.success && response.data != null) {
    final quizResult = response.data!;
    
    // Close bottom sheet terlebih dahulu, lalu navigate ke result page
    Navigator.pop(context); // Tutup bottom sheet
    Navigator.pushNamed(
      context,
      '/quiz-result',
      arguments: {
        'quiz': quizResult,
        'attempt': attempt,
      },
    );
  } else {
    // Fallback: buat quiz dummy dari attempt data
    final fallbackQuiz = Quiz(
      id: quizId,
      title: attempt.quizTitle ?? 'Quiz $quizId',
      description: 'Detail hasil kuis',
      date: DateTime.now(),
      questionCount: attempt.totalQuestions,
      completed: true,
      score: attempt.score,
      attemptCount: 1,
      lastAttempt: attempt.completedAt,
      bestScore: attempt.score,
    );
    
    Navigator.pop(context); // Tutup bottom sheet
    Navigator.pushNamed(
      context,
      '/quiz-result',
      arguments: {
        'quiz': fallbackQuiz,
        'attempt': attempt,
      },
    );
  }
}
  Widget _buildAttemptDetails(QuizAttempt attempt) {
    final scoreColor = _getScoreColor(attempt.score);
    final scoreStatus = _getScoreStatus(attempt.score);

    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 60,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.text.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          
          // Header
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: scoreColor.withOpacity(0.2),
                  shape: BoxShape.circle,
                  border: Border.all(color: scoreColor.withOpacity(0.5)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${attempt.score.toStringAsFixed(0)}%',
                      style: TextStyle(
                        color: scoreColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      scoreStatus,
                      style: TextStyle(
                        color: scoreColor,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      attempt.quizTitle ?? 'Quiz ${attempt.quizId}',
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (attempt.completedAt != null)
                      Text(
                        'Diselesaikan: ${_formatDate(attempt.completedAt!)}',
                        style: TextStyle(
                          color: AppColors.text.withOpacity(0.6),
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Stats
          Row(
            children: [
              _buildDetailItem(
                Icons.check_circle,
                '${attempt.correctAnswers} Benar',
                Colors.green,
              ),
              const SizedBox(width: 12),
              _buildDetailItem(
                Icons.cancel,
                '${attempt.incorrectAnswers} Salah',
                Colors.red,
              ),
              const SizedBox(width: 12),
              _buildDetailItem(
                Icons.quiz,
                '${attempt.totalQuestions} Soal',
                AppColors.primary,
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Accuracy
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.primary.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.analytics,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Akurasi: ${attempt.accuracy.toStringAsFixed(1)}%',
                        style: TextStyle(
                          color: AppColors.text,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${attempt.correctAnswers} dari ${attempt.totalQuestions} soal dijawab dengan benar',
                        style: TextStyle(
                          color: AppColors.text.withOpacity(0.6),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Status
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: scoreColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: scoreColor.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                Icon(
                  attempt.score >= 60 ? Icons.emoji_events : Icons.warning,
                  color: scoreColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    attempt.score >= 60 
                        ? 'Selamat! Anda lulus kuis ini'
                        : 'Anda perlu lebih banyak belajar',
                    style: TextStyle(
                      color: scoreColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 20),
          
          SizedBox(
  width: double.infinity,
  height: 50,
  child: ElevatedButton(
    onPressed: () {
      // Hapus Navigator.pop(context) dan ganti dengan panggil service
      _showQuizResult(attempt.quizId, attempt);
    },
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.primary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
    child: Text(
      'Lihat Detail Hasil',
      style: TextStyle(
        color: AppColors.text,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    ),
  ),
),
        ],
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String text, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                text,
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays == 0) {
      return 'Hari ini ${DateFormat('HH:mm').format(date)}';
    } else if (difference.inDays == 1) {
      return 'Kemarin ${DateFormat('HH:mm').format(date)}';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} hari lalu';
    } else {
      return DateFormat('dd/MM/yyyy HH:mm').format(date);
    }
  }
}

