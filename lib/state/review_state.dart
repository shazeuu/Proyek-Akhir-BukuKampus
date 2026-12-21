import 'package:flutter/foundation.dart';

import '../models/book_review.dart';

/// Mengelola daftar catatan ulasan pribadi per buku.
class ReviewState extends ChangeNotifier {
  final List<BookReview> _reviews = [
    BookReview(
      id: 'rev_1',
      bookId: 'ol_flutter_apprentice',
      bookTitle: 'Flutter Apprentice',
      content: 'Bab 3 membahas navigasi dengan jelas.',
      createdAt: DateTime(2026, 12, 18, 10, 0),
      isSynced: true,
    ),
    BookReview(
      id: 'rev_2',
      bookId: 'ol_clean_code',
      bookTitle: 'Clean Code',
      content: 'Fokus penamaan fungsi yang rapi.',
      createdAt: DateTime(2026, 12, 16, 16, 15),
      isSynced: true,
    ),
  ];

  List<BookReview> get reviews => List.unmodifiable(_reviews);
  int get totalCount => _reviews.length;

  List<BookReview> reviewsForBook(String bookId) {
    return List.unmodifiable(
      _reviews.where((r) => r.bookId == bookId),
    );
  }

  void addReview({
    required String bookId,
    required String bookTitle,
    required String content,
  }) {
    final cleanTitle = bookTitle.trim();
    final cleanContent = content.trim();
    if (cleanTitle.isEmpty || cleanContent.isEmpty) return;

    final now = DateTime.now();
    _reviews.insert(
      0,
      BookReview(
        id: 'rev_${now.microsecondsSinceEpoch}',
        bookId: bookId.trim().isEmpty ? 'general' : bookId.trim(),
        bookTitle: cleanTitle,
        content: cleanContent,
        createdAt: now,
        isSynced: false,
      ),
    );
    notifyListeners();
  }

  void deleteReview(String id) {
    final before = _reviews.length;
    _reviews.removeWhere((r) => r.id == id);
    if (_reviews.length != before) {
      notifyListeners();
    }
  }

  /// Menghapus seluruh ulasan pribadi yang tersimpan.
  void clearAll() {
    if (_reviews.isEmpty) return;
    _reviews.clear();
    notifyListeners();
  }
}
