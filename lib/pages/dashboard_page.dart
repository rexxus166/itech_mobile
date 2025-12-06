// lib/pages/home_page.dart
import 'package:flutter/material.dart';
import 'package:iTech/constants/colors.dart';
import 'package:iTech/models/quiz.dart';
import 'package:iTech/models/quiz_attempt.dart';
import 'package:iTech/services/quiz_service.dart';
import 'package:iTech/services/user_session.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final UserSession _userSession = UserSession();
  final QuizService _quizService = QuizService();

  List<QuizAttempt> _recentAttempts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRecentActivity();
  }

  Future<void> _loadRecentActivity() async {
    final response = await _quizService.getQuizHistory();

    if (response.success && response.data != null) {
      setState(() {
        _recentAttempts = response.data!.take(3).toList(); // Ambil 3 terbaru
      });
    }

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _refreshData() async {
    setState(() {
      _isLoading = true;
    });
    await _loadRecentActivity();
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Selamat Pagi';
    } else if (hour < 15) {
      return 'Selamat Siang';
    } else if (hour < 19) {
      return 'Selamat Sore';
    } else {
      return 'Selamat Malam';
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _userSession.currentUser;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          'Dashboard',
          style: TextStyle(
            color: AppColors.text,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: AppColors.text),
            onPressed: _isLoading ? null : _refreshData,
          ),
          IconButton(
            icon: Icon(Icons.notifications, color: AppColors.text),
            onPressed: () {},
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        backgroundColor: AppColors.background,
        color: AppColors.primary,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primary,
                      AppColors.primary.withOpacity(0.7),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_getGreeting()}, ${user?.name.split(' ').first ?? 'User'}!', // PERBAIKAN: panggil method dengan ()
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Siap untuk belajar dan menguji pengetahuan Anda?',
                      style: TextStyle(
                        color: AppColors.text.withOpacity(0.9),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Quick Stats
                    if (user?.hasProfileData == true) ...[
                      Row(
                        children: [
                          _buildMiniStat(
                            '${user?.completedQuizzes ?? 0}',
                            'Kuis',
                          ),
                          const SizedBox(width: 16),
                          _buildMiniStat(
                            '${user?.averageScore?.toStringAsFixed(1) ?? '0'}%',
                            'Rata-rata',
                          ),
                          const SizedBox(width: 16),
                          _buildMiniStat(user?.rank ?? 'Beginner', 'Rank'),
                        ],
                      ),
                    ] else if (!_isLoading) ...[
                      Text(
                        'Mulai kerjakan kuis pertama Anda!',
                        style: TextStyle(
                          color: AppColors.text.withOpacity(0.8),
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // Quick Actions
              Text(
                'Quick Actions',
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _buildFeatureCard(
                    icon: Icons.quiz,
                    title: 'Kuis',
                    subtitle: 'Test pengetahuan',
                    color: AppColors.primary,
                    onTap: () {
                      Navigator.pushNamed(context, '/quiz-list');
                    },
                  ),
                  _buildFeatureCard(
                    icon: Icons.history,
                    title: 'Riwayat',
                    subtitle: 'Lihat history',
                    color: AppColors.secondary,
                    onTap: () {
                      Navigator.pushNamed(context, '/quiz-history');
                    },
                  ),
                  _buildFeatureCard(
                    icon: Icons.article,
                    title: 'Artikel',
                    subtitle: 'Baca artikel menarik',
                    color: Colors.blue,
                    onTap: () {
                      Navigator.pushNamed(context, '/artikel-list');
                    },
                  ),
                  _buildFeatureCard(
                    icon: Icons.person,
                    title: 'Profil',
                    subtitle: 'Akun saya',
                    color: Colors.purple,
                    onTap: () {
                      Navigator.pushNamed(context, '/profile');
                    },
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // Recent Activity
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Aktivitas Terbaru',
                    style: TextStyle(
                      color: AppColors.text,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (_recentAttempts.isNotEmpty)
                    TextButton(
                      onPressed: () {
                        Navigator.pushNamed(context, '/quiz-history');
                      },
                      child: Text(
                        'Lihat Semua',
                        style: TextStyle(color: AppColors.primary),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),

              if (_isLoading)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                )
              else if (_recentAttempts.isEmpty)
                _buildEmptyActivity()
              else
                ..._recentAttempts
                    .map((attempt) => _buildActivityItem(attempt))
                    ,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMiniStat(String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
            color: AppColors.text.withOpacity(0.7),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      color: AppColors.background.withOpacity(0.8),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  color: AppColors.text.withOpacity(0.7),
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActivityItem(QuizAttempt attempt) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: AppColors.background.withOpacity(0.8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.quiz, color: AppColors.primary, size: 20),
        ),
        title: Text(
          attempt.quizTitle ?? 'Kuis',
          style: TextStyle(color: AppColors.text, fontWeight: FontWeight.w500),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Skor: ${attempt.score.toStringAsFixed(1)}%',
              style: TextStyle(color: AppColors.text.withOpacity(0.7)),
            ),
            Text(
              '${attempt.correctAnswers}/${attempt.totalQuestions} benar • ${_formatDate(attempt.completedAt)}',
              style: TextStyle(
                color: AppColors.text.withOpacity(0.5),
                fontSize: 12,
              ),
            ),
          ],
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: AppColors.text.withOpacity(0.5),
        ),
        onTap: () {
          // Panggil service untuk melihat detail hasil
          _showQuizResult(attempt.quizId, attempt);
        },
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

      Navigator.pushNamed(
        context,
        '/quiz-result',
        arguments: {'quiz': quizResult, 'attempt': attempt},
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

      Navigator.pushNamed(
        context,
        '/quiz-result',
        arguments: {'quiz': fallbackQuiz, 'attempt': attempt},
      );
    }
  }

  Widget _buildEmptyActivity() {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: AppColors.background.withOpacity(0.8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(
              Icons.quiz_outlined,
              color: AppColors.text.withOpacity(0.3),
              size: 48,
            ),
            const SizedBox(height: 12),
            Text(
              'Belum ada aktivitas',
              style: TextStyle(
                color: AppColors.text.withOpacity(0.7),
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Mulai kerjakan kuis pertama Anda!',
              style: TextStyle(
                color: AppColors.text.withOpacity(0.5),
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/quiz-list');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              child: Text(
                'Mulai Kuis',
                style: TextStyle(color: AppColors.text),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';

    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 1) return 'Baru saja';
    if (difference.inHours < 1) return '${difference.inMinutes}m yang lalu';
    if (difference.inDays < 1) return '${difference.inHours}j yang lalu';
    if (difference.inDays < 7) return '${difference.inDays}h yang lalu';

    return '${date.day}/${date.month}/${date.year}';
  }
}
