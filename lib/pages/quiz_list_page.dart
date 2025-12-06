// lib/pages/quiz_list_page.dart
import 'package:flutter/material.dart';
import 'package:iTech/constants/colors.dart';
import 'package:iTech/models/quiz.dart';
import 'package:iTech/services/quiz_service.dart';

class QuizListPage extends StatefulWidget {
  const QuizListPage({super.key});

  @override
  State<QuizListPage> createState() => _QuizListPageState();
}

class _QuizListPageState extends State<QuizListPage> {
  final QuizService _quizService = QuizService();
  
  final List<Map<String, dynamic>> _categories = [
    {
      'id': 'math',
      'name': 'Matematika',
      'icon': Icons.calculate,
      'color': AppColors.primary,
    },
    {
      'id': 'science',
      'name': 'Sains',
      'icon': Icons.science,
      'color': Colors.green,
    },
    {
      'id': 'language',
      'name': 'Bahasa',
      'icon': Icons.language,
      'color': AppColors.secondary,
    },
    {
      'id': 'history',
      'name': 'Sejarah',
      'icon': Icons.history_edu,
      'color': Colors.orange,
    },
    {
      'id': 'technology',
      'name': 'Teknologi',
      'icon': Icons.computer,
      'color': Colors.purple,
    },
    {
      'id': 'general',
      'name': 'Pengetahuan Umum',
      'icon': Icons.public,
      'color': Colors.blue,
    },
  ];

  List<Quiz> _quizzes = [];
  bool _isLoading = true;
  String _selectedCategory = 'all';
  String _searchQuery = '';
  String _selectedDifficulty = 'all';

  @override
  void initState() {
    super.initState();
    _loadQuizzes();
  }

  Future<void> _loadQuizzes() async {
    final response = await _quizService.getQuizzes(
      search: _searchQuery.isEmpty ? null : _searchQuery,
      category: _selectedCategory == 'all' ? null : _selectedCategory,
      difficulty: _selectedDifficulty == 'all' ? null : _selectedDifficulty,
    );
    
    if (response.success && response.data != null) {
      setState(() {
        _quizzes = response.data!;
        _isLoading = false;
      });
    } else {
      // Handle error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text('Gagal memuat kuis: ${response.message}'),
          ),
        );
      }
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _refreshQuizzes() async {
    setState(() {
      _isLoading = true;
    });
    await _loadQuizzes();
  }

  List<Quiz> get _filteredQuizzes {
    // Filtering now handled by API, but we can add additional client-side filtering if needed
    return _quizzes;
  }

  void _startQuiz(Quiz quiz) async {
    // Cek apakah kuis sudah dikerjakan
    if (quiz.completed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.blue,
          content: Text('Kuis "${quiz.title}" sudah selesai dikerjakan'),
        ),
      );
      return;
    }

    final response = await _quizService.startQuiz(quiz.id);
    
    if (response.success && response.data != null) {
      final startedQuiz = response.data!;
      
      if (startedQuiz.hasQuestions) {
        Navigator.pushNamed(
          context, 
          '/quiz',
          arguments: startedQuiz,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text('Tidak ada pertanyaan untuk kuis ini'),
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text('Gagal memulai kuis: ${response.message}'),
        ),
      );
    }
  }

  void _showQuizDetails(Quiz quiz) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _buildQuizDetails(quiz),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          'Daftar Kuis',
          style: TextStyle(
            color: AppColors.text,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.search, color: AppColors.text),
            onPressed: _showSearchDialog,
          ),
          IconButton(
            icon: Icon(Icons.filter_list, color: AppColors.text),
            onPressed: _showFilterDialog,
          ),
          IconButton(
            icon: Icon(Icons.refresh, color: AppColors.text),
            onPressed: _isLoading ? null : _refreshQuizzes,
          ),
        ],
      ),
      body: Column(
        children: [
          // Quiz Count - langsung tampilkan count tanpa kategori di atas
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_filteredQuizzes.length} Kuis Ditemukan',
                  style: TextStyle(
                    color: AppColors.text.withOpacity(0.7),
                    fontSize: 14,
                  ),
                ),
                if (_selectedCategory != 'all' || _selectedDifficulty != 'all' || _searchQuery.isNotEmpty)
                  TextButton(
                    onPressed: _clearFilters,
                    child: Text(
                      'Hapus Filter',
                      style: TextStyle(color: AppColors.primary),
                    ),
                  ),
              ],
            ),
          ),

          // Quiz List
          Expanded(
            child: _isLoading
                ? _buildLoadingState()
                : _filteredQuizzes.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                        onRefresh: _refreshQuizzes,
                        backgroundColor: AppColors.background,
                        color: AppColors.primary,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _filteredQuizzes.length,
                          itemBuilder: (context, index) {
                            final quiz = _filteredQuizzes[index];
                            return _buildQuizCard(quiz);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuizCard(Quiz quiz) {
    // Find category based on quiz data - using description or title as fallback
    final category = _findCategoryForQuiz(quiz);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: AppColors.background.withOpacity(0.8),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () => _showQuizDetails(quiz),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Category Icon
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: category['color'].withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  category['icon'],
                  color: category['color'],
                ),
              ),
              const SizedBox(width: 16),

              // Quiz Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      quiz.title,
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
                        _buildQuizBadge('${quiz.questionCount} Soal'),
                        const SizedBox(width: 8),
                        if (quiz.attemptCount > 0)
                          _buildQuizBadge('${quiz.attemptCount}x Dicoba'),
                        if (quiz.bestScore != null) ...[
                          const SizedBox(width: 8),
                          _buildScoreBadge(quiz.bestScore!),
                        ],
                      ],
                    ),
                    if (quiz.completed)
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.emoji_events,
                            color: AppColors.secondary,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Skor: ${quiz.score.toStringAsFixed(0)}%',
                            style: TextStyle(
                              color: AppColors.secondary,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (quiz.lastAttempt != null) ...[
                            const SizedBox(width: 8),
                            Text(
                              '• ${_formatDate(quiz.lastAttempt!)}',
                              style: TextStyle(
                                color: AppColors.text.withOpacity(0.5),
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ],
                      ),
                  ],
                ),
              ),

              // Action Button - Tampilkan status completed
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: quiz.completed ? Colors.grey : AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: Icon(
                    quiz.completed ? Icons.check : Icons.play_arrow,
                    color: AppColors.text,
                    size: 20,
                  ),
                  onPressed: () => _startQuiz(quiz),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper method to find category based on quiz content
  Map<String, dynamic> _findCategoryForQuiz(Quiz quiz) {
    final title = quiz.title.toLowerCase();
    final description = quiz.description.toLowerCase();
    
    if (title.contains('matematika') || description.contains('matematika')) {
      return _categories[0];
    } else if (title.contains('sains') || title.contains('fisika') || title.contains('biologi') || description.contains('sains')) {
      return _categories[1];
    } else if (title.contains('bahasa') || description.contains('bahasa')) {
      return _categories[2];
    } else if (title.contains('sejarah') || description.contains('sejarah')) {
      return _categories[3];
    } else if (title.contains('teknologi') || title.contains('programming') || description.contains('teknologi')) {
      return _categories[4];
    } else {
      return _categories[5]; // General knowledge
    }
  }

  Widget _buildQuizBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.2),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: AppColors.primary,
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildScoreBadge(double score) {
    Color color;
    if (score >= 80) {
      color = Colors.green;
    } else if (score >= 60) {
      color = Colors.orange;
    } else {
      color = Colors.red;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        'Best: ${score.toStringAsFixed(0)}%',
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
            'Memuat kuis...',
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
            Icons.quiz_outlined,
            color: AppColors.text.withOpacity(0.3),
            size: 80,
          ),
          const SizedBox(height: 16),
          Text(
            'Tidak ada kuis ditemukan',
            style: TextStyle(
              color: AppColors.text.withOpacity(0.7),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Coba ubah filter atau kata kunci pencarian',
            style: TextStyle(
              color: AppColors.text.withOpacity(0.5),
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _clearFilters,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Tampilkan Semua Kuis',
              style: TextStyle(color: AppColors.text),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuizDetails(Quiz quiz) {
    final category = _findCategoryForQuiz(quiz);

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
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: category['color'].withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  category['icon'],
                  color: category['color'],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      quiz.title,
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${quiz.questionCount} Soal • ${quiz.attemptCount}x Dicoba',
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
          const SizedBox(height: 16),
          Text(
            quiz.description,
            style: TextStyle(
              color: AppColors.text.withOpacity(0.7),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 20),
          
          // Stats Row
          Row(
            children: [
              _buildDetailItem(
                Icons.quiz,
                '${quiz.questionCount} Soal',
              ),
              const SizedBox(width: 12),
              _buildDetailItem(
                Icons.trending_up,
                '${quiz.attemptCount}x Dicoba',
              ),
              const SizedBox(width: 12),
              if (quiz.bestScore != null)
                _buildDetailItem(
                  Icons.emoji_events,
                  'Best: ${quiz.bestScore!.toStringAsFixed(0)}%',
                ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Additional Info
          if (quiz.completed) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.secondary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.secondary.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.emoji_events,
                    color: AppColors.secondary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Skor Terakhir: ${quiz.score.toStringAsFixed(0)}%',
                          style: TextStyle(
                            color: AppColors.secondary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (quiz.lastAttempt != null)
                          Text(
                            'Pada: ${_formatDate(quiz.lastAttempt!)}',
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
            const SizedBox(height: 16),
          ],
          
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Close bottom sheet
                _startQuiz(quiz);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: quiz.completed ? Colors.grey : AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                quiz.completed ? 'Sudah Dikerjakan' : 'Mulai Kuis',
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

  Widget _buildDetailItem(IconData icon, String text) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.background.withOpacity(0.8),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.primary, size: 16),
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

  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.background,
        title: Text(
          'Cari Kuis',
          style: TextStyle(color: AppColors.text),
        ),
        content: TextField(
          controller: TextEditingController(text: _searchQuery),
          style: TextStyle(color: AppColors.text),
          decoration: InputDecoration(
            hintText: 'Masukkan judul kuis...',
            hintStyle: TextStyle(color: AppColors.text.withOpacity(0.5)),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.primary),
            ),
          ),
          onChanged: (value) {
            setState(() {
              _searchQuery = value;
            });
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _searchQuery = '';
              });
              _loadQuizzes();
            },
            child: Text(
              'Hapus',
              style: TextStyle(color: AppColors.text.withOpacity(0.7)),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _loadQuizzes();
            },
            child: Text(
              'Cari',
              style: TextStyle(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            backgroundColor: AppColors.background,
            title: Text(
              'Filter Kuis',
              style: TextStyle(color: AppColors.text),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildFilterOption('Semua Tingkat', 'all'),
                _buildFilterOption('Mudah', 'Mudah'),
                _buildFilterOption('Sedang', 'Sedang'),
                _buildFilterOption('Sulit', 'Sulit'),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  setState(() {
                    _selectedDifficulty = 'all';
                  });
                  _loadQuizzes();
                },
                child: Text(
                  'Reset',
                  style: TextStyle(color: AppColors.text.withOpacity(0.7)),
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _loadQuizzes();
                },
                child: Text(
                  'Terapkan',
                  style: TextStyle(color: AppColors.primary),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilterOption(String text, String value) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Radio<String>(
        value: value,
        groupValue: _selectedDifficulty,
        onChanged: (newValue) {
          setState(() {
            _selectedDifficulty = newValue!;
          });
        },
        fillColor: WidgetStateProperty.all(AppColors.primary),
      ),
      title: Text(
        text,
        style: TextStyle(color: AppColors.text),
      ),
      onTap: () {
        setState(() {
          _selectedDifficulty = value;
        });
      },
    );
  }

  void _clearFilters() {
    setState(() {
      _selectedCategory = 'all';
      _searchQuery = '';
      _selectedDifficulty = 'all';
    });
    _loadQuizzes();
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays == 0) {
      return 'Hari ini';
    } else if (difference.inDays == 1) {
      return 'Kemarin';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} hari lalu';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}