/// Model catatan ulasan pribadi mahasiswa per buku referensi.
class BookReview {
  const BookReview({
    required this.id,
    required this.bookId,
    required this.bookTitle,
    required this.content,
    required this.createdAt,
    this.isSynced = false,
  });

  final String id;
  final String bookId;
  final String bookTitle;
  final String content;
  final DateTime createdAt;
  final bool isSynced;

  BookReview copyWith({
    String? id,
    String? bookId,
    String? bookTitle,
    String? content,
    DateTime? createdAt,
    bool? isSynced,
  }) {
    return BookReview(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      bookTitle: bookTitle ?? this.bookTitle,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  /// Membuat [BookReview] dari respons JSON REST API (mis. JSONPlaceholder /posts).
  factory BookReview.fromJson(Map<String, dynamic> json) {
    return BookReview(
      id: (json['id'] ?? '').toString(),
      bookId: (json['bookId'] ?? json['userId'] ?? 'general').toString(),
      bookTitle: (json['bookTitle'] ?? json['title'] ?? 'Tanpa Judul')
          .toString(),
      content: (json['content'] ?? json['body'] ?? '').toString(),
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      isSynced: true,
    );
  }

  /// Mengonversi ulasan menjadi payload JSON untuk operasi POST REST API.
  Map<String, dynamic> toJson() {
    return {
      'title': bookTitle,
      'body': content,
      'bookId': bookId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// Konversi dari baris SQLite (`review_drafts`) atau dokumen Firestore.
  factory BookReview.fromMap(Map<String, dynamic> map) {
    final rawCreated = map['created_at'] ?? map['createdAt'];
    final rawSynced = map['is_synced'] ?? map['isSynced'] ?? 0;

    return BookReview(
      id: (map['id'] ?? '').toString(),
      bookId: (map['book_id'] ?? map['bookId'] ?? '').toString(),
      bookTitle: (map['book_title'] ?? map['bookTitle'] ?? 'Tanpa Judul')
          .toString(),
      content: (map['content'] ?? '').toString(),
      createdAt: rawCreated is DateTime
          ? rawCreated
          : DateTime.tryParse(rawCreated?.toString() ?? '') ?? DateTime.now(),
      isSynced: rawSynced is bool ? rawSynced : rawSynced == 1,
    );
  }

  /// Konversi ke baris tabel SQLite `review_drafts`.
  Map<String, dynamic> toMap() {
    return {
      'book_id': bookId,
      'book_title': bookTitle,
      'content': content,
      'created_at': createdAt.toIso8601String(),
      'is_synced': isSynced ? 1 : 0,
    };
  }

  /// Konversi ke dokumen Firestore `users/{uid}/reviews/{reviewId}`.
  Map<String, dynamic> toFirestoreMap() {
    return {
      'bookId': bookId,
      'bookTitle': bookTitle,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
