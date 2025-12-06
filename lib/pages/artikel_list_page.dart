import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:iTech/constants/colors.dart';
import 'package:iTech/models/artikel.dart';
import 'package:iTech/services/artikel_service.dart';

class ArtikelListPage extends StatefulWidget {
  const ArtikelListPage({super.key});

  @override
  State<ArtikelListPage> createState() => _ArtikelListPageState();
}

class _ArtikelListPageState extends State<ArtikelListPage> {
  final ArtikelService _artikelService = ArtikelService();

  List<Artikel> _artikels = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadArtikels();
  }

  Future<void> _loadArtikels() async {
    final response = await _artikelService.getArtikels();

    print('Response success: ${response.success}');
    print('Response message: ${response.message}');
    print('Data length: ${response.data?.length ?? 0}');

    if (response.success &&
        response.data != null &&
        response.data!.isNotEmpty) {
      print('First artikel: ${response.data![0].judul}');
      setState(() {
        _artikels = response.data!;
        _isLoading = false;
      });
    } else {
      print('Error or empty data: ${response.message}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text(
              response.data?.isEmpty ?? true
                  ? 'Tidak ada artikel tersedia'
                  : 'Gagal memuat artikel: ${response.message}',
            ),
          ),
        );
      }
      setState(() {
        _isLoading = false;
        _artikels = [];
      });
    }
  }

  Future<void> _refreshArtikels() async {
    setState(() {
      _isLoading = true;
    });
    await _loadArtikels();
  }

  List<Artikel> get _filteredArtikels {
    if (_searchQuery.isEmpty) {
      return _artikels;
    }
    return _artikels.where((artikel) {
      return artikel.judul.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          artikel.isi.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          artikel.author.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.background,
        title: Text('Cari Artikel', style: TextStyle(color: AppColors.text)),
        content: TextField(
          controller: TextEditingController(text: _searchQuery),
          style: TextStyle(color: AppColors.text),
          decoration: InputDecoration(
            hintText: 'Masukkan kata kunci...',
            hintStyle: TextStyle(color: AppColors.text.withOpacity(0.5)),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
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
              _loadArtikels();
            },
            child: Text(
              'Hapus',
              style: TextStyle(color: AppColors.text.withOpacity(0.7)),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _loadArtikels();
            },
            child: Text('Cari', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  void _showArtikelDetails(Artikel artikel) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true, // Important for long content
      builder: (context) => _buildArtikelDetails(artikel),
    );
  }

  void _clearSearch() {
    setState(() {
      _searchQuery = '';
    });
    _loadArtikels();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          'Daftar Artikel',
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
            icon: Icon(Icons.refresh, color: AppColors.text),
            onPressed: _isLoading ? null : _refreshArtikels,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_filteredArtikels.length} Artikel Ditemukan',
                  style: TextStyle(
                    color: AppColors.text.withOpacity(0.7),
                    fontSize: 14,
                  ),
                ),
                if (_searchQuery.isNotEmpty)
                  TextButton(
                    onPressed: _clearSearch,
                    child: Text(
                      'Hapus Pencarian',
                      style: TextStyle(color: AppColors.primary),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? _buildLoadingState()
                : _filteredArtikels.isEmpty
                ? _buildEmptyState()
                : RefreshIndicator(
                    onRefresh: _refreshArtikels,
                    backgroundColor: AppColors.background,
                    color: AppColors.primary,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _filteredArtikels.length,
                      itemBuilder: (context, index) {
                        final artikel = _filteredArtikels[index];
                        return _buildArtikelCard(artikel);
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildArtikelCard(Artikel artikel) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: AppColors.background.withOpacity(0.8),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _showArtikelDetails(artikel),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.article, color: AppColors.primary),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      artikel.judul,
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),

                    SizedBox(
                      height: 40,
                      child: Html(
                        data: _getPreviewContent(artikel.isi),
                        style: {
                          "body": Style(
                            color: AppColors.text.withOpacity(0.7),
                            fontSize: FontSize(12),
                            lineHeight: LineHeight(1.3),
                            margin: Margins.zero,
                            maxLines: 2,
                            textOverflow: TextOverflow.ellipsis,
                          ),
                          "p": Style(
                            margin: Margins.zero,
                            maxLines: 2,
                            textOverflow: TextOverflow.ellipsis,
                          ),
                          "strong": Style(
                            fontWeight: FontWeight.bold,
                            color: AppColors.text.withOpacity(0.8),
                          ),
                          "b": Style(
                            fontWeight: FontWeight.bold,
                            color: AppColors.text.withOpacity(0.8),
                          ),
                          "em": Style(fontStyle: FontStyle.italic),
                          "i": Style(fontStyle: FontStyle.italic),
                          "ul": Style(display: Display.none),
                          "ol": Style(display: Display.none),
                          "h1": Style(display: Display.none),
                          "h2": Style(display: Display.none),
                          "h3": Style(display: Display.none),
                        },
                      ),
                    ),

                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.person,
                          color: AppColors.text.withOpacity(0.5),
                          size: 12,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          artikel.author,
                          style: TextStyle(
                            color: AppColors.text.withOpacity(0.5),
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Icon(
                          Icons.calendar_today,
                          color: AppColors.text.withOpacity(0.5),
                          size: 12,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          artikel.formattedDate,
                          style: TextStyle(
                            color: AppColors.text.withOpacity(0.5),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: AppColors.text.withOpacity(0.5)),
            ],
          ),
        ),
      ),
    );
  }

  // Helper method untuk mendapatkan konten preview yang optimal
  String _getPreviewContent(String htmlContent) {
    // Limit panjang konten untuk preview
    final limitedContent = htmlContent.length > 150
        ? '${htmlContent.substring(0, 150)}...'
        : htmlContent;

    // Remove complex tags yang tidak perlu untuk preview
    return limitedContent
        .replaceAll('<ul>', '')
        .replaceAll('</ul>', '')
        .replaceAll('<ol>', '')
        .replaceAll('</ol>', '')
        .replaceAll('<li>', '• ')
        .replaceAll('</li>', ' ')
        .replaceAll('<h1>', '')
        .replaceAll('</h1>', ' ')
        .replaceAll('<h2>', '')
        .replaceAll('</h2>', ' ')
        .replaceAll('<h3>', '')
        .replaceAll('</h3>', ' ');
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
            'Tidak ada artikel ditemukan',
            style: TextStyle(
              color: AppColors.text.withOpacity(0.7),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isEmpty
                ? 'Belum ada artikel yang tersedia'
                : 'Coba ubah kata kunci pencarian',
            style: TextStyle(
              color: AppColors.text.withOpacity(0.5),
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          if (_searchQuery.isNotEmpty)
            ElevatedButton(
              onPressed: _clearSearch,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Tampilkan Semua Artikel',
                style: TextStyle(color: AppColors.text),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildArtikelDetails(Artikel artikel) {
    return Container(
      padding: const EdgeInsets.all(24),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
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
                  color: AppColors.primary.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.article, color: AppColors.primary),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      artikel.judul,
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Oleh: ${artikel.author}',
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

          // Ganti Text biasa dengan Html widget
          Expanded(
            child: SingleChildScrollView(
              child: Html(
                data: artikel.isi,
                style: {
                  "body": Style(
                    color: AppColors.text.withOpacity(0.9),
                    fontSize: FontSize(14),
                    lineHeight: LineHeight(1.5),
                    margin: Margins.zero,
                  ),
                  "p": Style(margin: Margins.only(bottom: 12)),
                  "h1": Style(
                    color: AppColors.text,
                    fontSize: FontSize(20),
                    fontWeight: FontWeight.bold,
                    margin: Margins.only(bottom: 12, top: 16),
                  ),
                  "h2": Style(
                    color: AppColors.text,
                    fontSize: FontSize(18),
                    fontWeight: FontWeight.bold,
                    margin: Margins.only(bottom: 10, top: 14),
                  ),
                  "h3": Style(
                    color: AppColors.text,
                    fontSize: FontSize(16),
                    fontWeight: FontWeight.bold,
                    margin: Margins.only(bottom: 8, top: 12),
                  ),
                  "strong": Style(
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                  "b": Style(
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                  "em": Style(fontStyle: FontStyle.italic),
                  "i": Style(fontStyle: FontStyle.italic),
                  "ul": Style(margin: Margins.only(bottom: 12)),
                  "ol": Style(margin: Margins.only(bottom: 12)),
                  "li": Style(margin: Margins.only(bottom: 4)),
                },
              ),
            ),
          ),

          const SizedBox(height: 20),
          Row(
            children: [
              _buildDetailItem(Icons.person, artikel.author),
              const SizedBox(width: 12),
              _buildDetailItem(Icons.calendar_today, artikel.formattedDate),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Tutup',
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
}
