import 'package:flutter/material.dart';
import 'package:iTech/constants/colors.dart';
import 'package:iTech/models/artikel.dart';
import 'package:iTech/services/artikel_service.dart';

class ArtikelShowPage extends StatefulWidget {
  final String slug;

  const ArtikelShowPage({super.key, required this.slug});

  @override
  State<ArtikelShowPage> createState() => _ArtikelShowPageState();
}

class _ArtikelShowPageState extends State<ArtikelShowPage> {
  final ArtikelService _artikelService = ArtikelService();

  Artikel? _artikel;
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadArtikel();
  }

  Future<void> _loadArtikel() async {
    final response = await _artikelService.getArtikelBySlug(widget.slug);

    if (response.success && response.data != null) {
      setState(() {
        _artikel = response.data!;
        _isLoading = false;
      });
    } else {
      setState(() {
        _errorMessage = response.message;
        _isLoading = false;
      });
    }
  }

  Future<void> _refreshArtikel() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });
    await _loadArtikel();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _isLoading
          ? _buildLoadingState()
          : _errorMessage.isNotEmpty
          ? _buildErrorState()
          : _artikel == null
          ? _buildEmptyState()
          : _buildArtikelContent(),
    );
  }

  Widget _buildArtikelContent() {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          backgroundColor: AppColors.background,
          expandedHeight: 200,
          floating: false,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.primary.withOpacity(0.3),
                    AppColors.background,
                  ],
                ),
              ),
              child: const Icon(Icons.article, size: 80, color: Colors.white),
            ),
          ),
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: AppColors.text),
            onPressed: () => Navigator.pop(context),
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.refresh, color: AppColors.text),
              onPressed: _refreshArtikel,
            ),
            IconButton(
              icon: Icon(Icons.share, color: AppColors.text),
              onPressed: _shareArtikel,
            ),
          ],
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _artikel!.judul,
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.person,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _artikel!.author,
                            style: TextStyle(
                              color: AppColors.text,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Penulis',
                            style: TextStyle(
                              color: AppColors.text.withOpacity(0.6),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.primary.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            color: AppColors.primary,
                            size: 14,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _artikel!.formattedDate,
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Container(height: 1, color: AppColors.text.withOpacity(0.1)),
                const SizedBox(height: 24),
                _buildHtmlContent(_artikel!.isi),
                // Ganti Text biasa dengan Html widget
                const SizedBox(height: 32),
                _buildArtikelStats(),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHtmlContent(String html) {
    // Simple HTML tag removal and formatting
    final text = html
        .replaceAll('<p>', '')
        .replaceAll('</p>', '\n\n')
        .replaceAll('<strong>', '')
        .replaceAll('</strong>', '')
        .replaceAll('<b>', '')
        .replaceAll('</b>', '')
        .replaceAll('<em>', '')
        .replaceAll('</em>', '')
        .replaceAll('<i>', '')
        .replaceAll('</i>', '')
        .replaceAll('<ul>', '')
        .replaceAll('</ul>', '')
        .replaceAll('<ol>', '')
        .replaceAll('</ol>', '')
        .replaceAll('<li>', '• ')
        .replaceAll('</li>', '\n')
        .replaceAll(RegExp(r'<[^>]*>'), '') // Remove any remaining tags
        .replaceAll('\n\n\n', '\n\n') // Remove extra newlines
        .trim();

    return Text(
      text,
      style: TextStyle(
        color: AppColors.text.withOpacity(0.9),
        fontSize: 16,
        height: 1.6,
      ),
    );
  }

  Widget _buildArtikelStats() {
    // Untuk statistik, gunakan plain text tanpa HTML tags
    final plainText = _artikel!.isi.replaceAll(RegExp(r'<[^>]*>'), '');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.text.withOpacity(0.1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            Icons.schedule,
            'Dibaca',
            '${_calculateReadTime(plainText)} min',
          ),
          _buildStatItem(
            Icons.text_fields,
            'Kata',
            '${_countWords(plainText)}',
          ),
          _buildStatItem(Icons.article, 'Karakter', '${plainText.length}'),
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(height: 8),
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
            fontSize: 12,
          ),
        ),
      ],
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
            'Memuat artikel...',
            style: TextStyle(
              color: AppColors.text.withOpacity(0.7),
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, color: Colors.red, size: 80),
          const SizedBox(height: 16),
          Text(
            'Gagal memuat artikel',
            style: TextStyle(
              color: AppColors.text,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _errorMessage,
            style: TextStyle(
              color: AppColors.text.withOpacity(0.7),
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _refreshArtikel,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text('Coba Lagi', style: TextStyle(color: AppColors.text)),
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
            Icons.article_outlined,
            color: AppColors.text.withOpacity(0.3),
            size: 80,
          ),
          const SizedBox(height: 16),
          Text(
            'Artikel tidak ditemukan',
            style: TextStyle(
              color: AppColors.text.withOpacity(0.7),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Artikel dengan slug "${widget.slug}" tidak ditemukan',
            style: TextStyle(
              color: AppColors.text.withOpacity(0.5),
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text('Kembali', style: TextStyle(color: AppColors.text)),
          ),
        ],
      ),
    );
  }

  void _shareArtikel() {
    if (_artikel != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.primary,
          content: Text('Berbagi artikel: ${_artikel!.judul}'),
        ),
      );
    }
  }

  int _countWords(String text) {
    if (text.isEmpty) return 0;
    return text.split(RegExp(r'\s+')).length;
  }

  int _calculateReadTime(String text) {
    final words = _countWords(text);
    final minutes = (words / 200).ceil();
    return minutes < 1 ? 1 : minutes;
  }
}
