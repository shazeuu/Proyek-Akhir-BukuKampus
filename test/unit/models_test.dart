import 'package:flutter_test/flutter_test.dart';

import 'package:buku_kampus/models/book.dart';
import 'package:buku_kampus/models/book_review.dart';
import 'package:buku_kampus/models/reading_item.dart';

void main() {
  group('Model Dart Serialization Tests', () {
    test('Book.fromJson memetakan respons Open Library dan toMap/fromMap konsisten', () {
      final book = Book.fromJson({
        'key': '/works/OL123W',
        'title': 'Clean Architecture',
        'author_name': ['Robert C. Martin'],
        'first_publish_year': 2017,
        'cover_i': 998877,
      });

      expect(book.id, '_works_OL123W');
      expect(book.title, 'Clean Architecture');
      expect(book.author, 'Robert C. Martin');
      expect(book.publishYear, 2017);
      expect(
        book.coverUrl,
        'https://covers.openlibrary.org/b/id/998877-M.jpg',
      );

      final mapped = book.toMap(query: 'clean');
      final restored = Book.fromMap(mapped);
      expect(restored, equals(book));
    });

    test('ReadingItem mendukung fromBook, toMap/fromMap, toFirestoreMap, dan label status', () {
      const book = Book(
        id: 'ol_1',
        title: 'Flutter Apprentice',
        author: 'raywenderlich Team',
        publishYear: 2021,
      );
      final now = DateTime(2026, 12, 22, 10, 0);
      final item = ReadingItem.fromBook(
        book,
        status: ReadingStatus.sedangDibaca,
        updatedAt: now,
        isSynced: true,
      );

      expect(ReadingStatus.labelOf(ReadingStatus.inginDibaca), 'Ingin Dibaca');
      expect(ReadingStatus.labelOf(ReadingStatus.sedangDibaca), 'Sedang Dibaca');
      expect(ReadingStatus.labelOf(ReadingStatus.selesai), 'Selesai');

      final fromSqlite = ReadingItem.fromMap(item.toMap());
      expect(fromSqlite.bookId, 'ol_1');
      expect(fromSqlite.status, ReadingStatus.sedangDibaca);
      expect(fromSqlite.isSynced, isTrue);

      final firestoreMap = item.toFirestoreMap();
      expect(firestoreMap['bookId'], 'ol_1');
      expect(firestoreMap['updatedAt'], now.toIso8601String());
      expect(firestoreMap.containsKey('is_synced'), isFalse);
    });

    test('BookReview mendukung fromJson/toJson, toMap/fromMap, dan toFirestoreMap', () {
      final now = DateTime(2026, 12, 22, 12, 30);
      final review = BookReview(
        id: '10',
        bookId: 'ol_clean_code',
        bookTitle: 'Clean Code',
        content: 'Penamaan variabel sangat jelas.',
        createdAt: now,
        isSynced: false,
      );

      final apiPayload = review.toJson();
      expect(apiPayload['title'], 'Clean Code');
      expect(apiPayload['body'], 'Penamaan variabel sangat jelas.');

      final fromApi = BookReview.fromJson({
        'id': 101,
        'title': 'Clean Code',
        'body': 'Isi dari server',
        'bookId': 'ol_clean_code',
      });
      expect(fromApi.id, '101');
      expect(fromApi.isSynced, isTrue);

      final fromSqlite = BookReview.fromMap({...review.toMap(), 'id': 10});
      expect(fromSqlite.id, '10');
      expect(fromSqlite.isSynced, isFalse);

      final fsMap = review.toFirestoreMap();
      expect(fsMap.keys, containsAll(['bookId', 'bookTitle', 'content', 'createdAt']));
      expect(fsMap.length, 4);
    });
  });
}
