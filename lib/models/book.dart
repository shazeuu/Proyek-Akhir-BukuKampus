/// Model buku referensi kuliah dari Open Library Search API dan cache lokal.
class Book {
  const Book({
    required this.id,
    required this.title,
    required this.author,
    this.publishYear,
    this.coverUrl,
  });

  final String id;
  final String title;
  final String author;
  final int? publishYear;
  final String? coverUrl;

  Book copyWith({
    String? id,
    String? title,
    String? author,
    int? publishYear,
    String? coverUrl,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      publishYear: publishYear ?? this.publishYear,
      coverUrl: coverUrl ?? this.coverUrl,
    );
  }

  /// Membuat [Book] dari respons JSON Open Library atau format JSON umum.
  factory Book.fromJson(Map<String, dynamic> json) {
    final rawKey = (json['key'] ?? json['id'] ?? '').toString();
    final id = rawKey.isNotEmpty
        ? rawKey.replaceAll('/', '_')
        : (json['title'] ?? '').toString().hashCode.toString();

    String authorName = 'Penulis Tidak Diketahui';
    final authors = json['author_name'];
    if (authors is List && authors.isNotEmpty) {
      authorName = authors.first.toString();
    } else if (json['author'] != null &&
        json['author'].toString().trim().isNotEmpty) {
      authorName = json['author'].toString();
    }

    int? year;
    final rawYear = json['first_publish_year'] ?? json['publishYear'];
    if (rawYear is int) {
      year = rawYear;
    } else if (rawYear is num) {
      year = rawYear.toInt();
    } else if (rawYear != null) {
      year = int.tryParse(rawYear.toString());
    }

    String? cover = json['coverUrl']?.toString();
    final coverId = json['cover_i'];
    if ((cover == null || cover.isEmpty) && coverId != null) {
      cover = 'https://covers.openlibrary.org/b/id/$coverId-M.jpg';
    }

    return Book(
      id: id,
      title: (json['title'] ?? 'Tanpa Judul').toString(),
      author: authorName,
      publishYear: year,
      coverUrl: cover,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'publishYear': publishYear,
      'coverUrl': coverUrl,
    };
  }

  /// Konversi dari baris tabel SQLite `search_cache`.
  factory Book.fromMap(Map<String, dynamic> map) {
    final rawYear = map['publish_year'] ?? map['publishYear'];
    return Book(
      id: (map['id'] ?? '').toString(),
      title: (map['title'] ?? 'Tanpa Judul').toString(),
      author: (map['author'] ?? 'Penulis Tidak Diketahui').toString(),
      publishYear: rawYear is num ? rawYear.toInt() : null,
      coverUrl: (map['cover_url'] ?? map['coverUrl'])?.toString(),
    );
  }

  /// Konversi ke baris tabel SQLite `search_cache`.
  Map<String, dynamic> toMap({String query = '', DateTime? cachedAt}) {
    return {
      'id': id,
      'query': query,
      'title': title,
      'author': author,
      'publish_year': publishYear,
      'cover_url': coverUrl,
      'cached_at': (cachedAt ?? DateTime.now()).toIso8601String(),
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Book &&
        other.id == id &&
        other.title == title &&
        other.author == author &&
        other.publishYear == publishYear &&
        other.coverUrl == coverUrl;
  }

  @override
  int get hashCode => Object.hash(id, title, author, publishYear, coverUrl);
}
