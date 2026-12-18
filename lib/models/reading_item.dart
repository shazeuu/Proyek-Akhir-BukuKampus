import 'book.dart';

/// Konstanta status daftar bacaan pribadi pada aplikasi BukuKampus.
class ReadingStatus {
  static const String inginDibaca = 'ingin_dibaca';
  static const String sedangDibaca = 'sedang_dibaca';
  static const String selesai = 'selesai';

  static const List<String> all = [inginDibaca, sedangDibaca, selesai];

  static String labelOf(String status) {
    switch (status) {
      case sedangDibaca:
        return 'Sedang Dibaca';
      case selesai:
        return 'Selesai';
      case inginDibaca:
      default:
        return 'Ingin Dibaca';
    }
  }
}

/// Model item daftar bacaan mahasiswa yang disinkronkan antara SQLite dan Firestore.
class ReadingItem {
  const ReadingItem({
    required this.bookId,
    required this.title,
    required this.author,
    this.publishYear,
    this.coverUrl,
    required this.status,
    required this.updatedAt,
    this.isSynced = false,
  });

  final String bookId;
  final String title;
  final String author;
  final int? publishYear;
  final String? coverUrl;
  final String status;
  final DateTime updatedAt;
  final bool isSynced;

  ReadingItem copyWith({
    String? bookId,
    String? title,
    String? author,
    int? publishYear,
    String? coverUrl,
    String? status,
    DateTime? updatedAt,
    bool? isSynced,
  }) {
    return ReadingItem(
      bookId: bookId ?? this.bookId,
      title: title ?? this.title,
      author: author ?? this.author,
      publishYear: publishYear ?? this.publishYear,
      coverUrl: coverUrl ?? this.coverUrl,
      status: status ?? this.status,
      updatedAt: updatedAt ?? this.updatedAt,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  /// Mengubah [ReadingItem] kembali menjadi objek [Book] untuk passing data.
  Book toBook() {
    return Book(
      id: bookId,
      title: title,
      author: author,
      publishYear: publishYear,
      coverUrl: coverUrl,
    );
  }

  factory ReadingItem.fromBook(
    Book book, {
    String status = ReadingStatus.inginDibaca,
    DateTime? updatedAt,
    bool isSynced = false,
  }) {
    return ReadingItem(
      bookId: book.id,
      title: book.title,
      author: book.author,
      publishYear: book.publishYear,
      coverUrl: book.coverUrl,
      status: status,
      updatedAt: updatedAt ?? DateTime.now(),
      isSynced: isSynced,
    );
  }

  /// Konversi dari baris SQLite (`reading_items`) atau map Firestore.
  factory ReadingItem.fromMap(Map<String, dynamic> map) {
    final rawYear = map['publish_year'] ?? map['publishYear'];
    final rawUpdated = map['updated_at'] ?? map['updatedAt'];
    final rawSynced = map['is_synced'] ?? map['isSynced'] ?? 0;

    return ReadingItem(
      bookId: (map['book_id'] ?? map['bookId'] ?? '').toString(),
      title: (map['title'] ?? 'Tanpa Judul').toString(),
      author: (map['author'] ?? 'Penulis Tidak Diketahui').toString(),
      publishYear: rawYear is num ? rawYear.toInt() : null,
      coverUrl: (map['cover_url'] ?? map['coverUrl'])?.toString(),
      status: (map['status'] ?? ReadingStatus.inginDibaca).toString(),
      updatedAt: rawUpdated is DateTime
          ? rawUpdated
          : DateTime.tryParse(rawUpdated?.toString() ?? '') ?? DateTime.now(),
      isSynced: rawSynced is bool ? rawSynced : rawSynced == 1,
    );
  }

  /// Konversi ke baris tabel SQLite `reading_items`.
  Map<String, dynamic> toMap() {
    return {
      'book_id': bookId,
      'title': title,
      'author': author,
      'publish_year': publishYear,
      'cover_url': coverUrl,
      'status': status,
      'updated_at': updatedAt.toIso8601String(),
      'is_synced': isSynced ? 1 : 0,
    };
  }

  /// Konversi ke dokumen Firestore `users/{uid}/reading_list/{bookId}`.
  Map<String, dynamic> toFirestoreMap() {
    return {
      'bookId': bookId,
      'title': title,
      'author': author,
      'publishYear': publishYear,
      'coverUrl': coverUrl,
      'status': status,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
