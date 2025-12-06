class Artikel {
  final int id;
  final String judul;
  final String isi;
  final String author;
  final String slug;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Artikel({
    required this.id,
    required this.judul,
    required this.isi,
    required this.author,
    required this.slug,
    this.createdAt,
    this.updatedAt,
  });

  factory Artikel.fromJson(Map<String, dynamic> json) {
    return Artikel(
      id: json['id'] ?? 0,
      judul: json['judul'] ?? '',
      isi: json['isi'] ?? '',
      author: json['author'] ?? '',
      slug: json['slug'] ?? '',
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'judul': judul,
      'isi': isi,
      'author': author,
      'slug': slug,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  // Helper method untuk mendapatkan excerpt/singkatan
  String get excerpt {
    if (isi.length <= 100) return isi;
    return '${isi.substring(0, 100)}...';
  }

  // Helper method untuk format tanggal
  String get formattedDate {
    if (createdAt == null) return '';
    return '${createdAt!.day}/${createdAt!.month}/${createdAt!.year}';
  }
}