import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:buku_kampus/models/book_review.dart';
import 'package:buku_kampus/services/open_library_service.dart';
import 'package:buku_kampus/services/review_api_service.dart';

void main() {
  group('REST API Service Tests', () {
    test('OpenLibraryService.searchBooks mengembalikan daftar Book saat HTTP 200', () async {
      final client = MockClient((request) async {
        expect(request.url.host, 'openlibrary.org');
        expect(request.url.path, '/search.json');
        expect(request.url.queryParameters['q'], 'flutter');
        return http.Response(
          jsonEncode({
            'docs': [
              {
                'key': '/works/OL1W',
                'title': 'Flutter Complete Reference',
                'author_name': ['Alberto Miola'],
                'first_publish_year': 2020,
              },
            ],
          }),
          200,
        );
      });

      final service = OpenLibraryService(client: client);
      final books = await service.searchBooks('flutter');

      expect(books, hasLength(1));
      expect(books.first.title, 'Flutter Complete Reference');
      expect(books.first.author, 'Alberto Miola');
      expect(books.first.publishYear, 2020);
    });

    test('OpenLibraryService.searchBooks melempar exception saat HTTP 500 dan timeout', () async {
      final errorClient = MockClient(
        (_) async => http.Response('Server Error', 500),
      );
      final errorService = OpenLibraryService(client: errorClient);
      await expectLater(
        errorService.searchBooks('flutter'),
        throwsA(isA<Exception>()),
      );

      final slowClient = MockClient((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 200));
        return http.Response('{}', 200);
      });
      final timeoutService = OpenLibraryService(
        client: slowClient,
        timeout: const Duration(milliseconds: 40),
      );
      await expectLater(
        timeoutService.searchBooks('flutter'),
        throwsA(
          predicate(
            (e) => e.toString().contains('batas waktu'),
          ),
        ),
      );
    });

    test('ReviewApiService.postReview mengirim POST (HTTP 201) dan mengembalikan ulasan tersinkron', () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/posts');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['title'], 'Clean Code');
        return http.Response(
          jsonEncode({
            'id': 101,
            'title': body['title'],
            'body': body['body'],
            'bookId': body['bookId'],
          }),
          201,
        );
      });

      final service = ReviewApiService(client: client);
      final result = await service.postReview(
        BookReview(
          id: '1',
          bookId: 'ol_clean_code',
          bookTitle: 'Clean Code',
          content: 'Sangat direkomendasikan.',
          createdAt: DateTime(2026, 12, 22),
        ),
      );

      expect(result.id, '101');
      expect(result.isSynced, isTrue);
      expect(result.bookTitle, 'Clean Code');
    });

    test('ReviewApiService.fetchReviews mem-parsing HTTP 200 dan gagal bersih saat HTTP 500', () async {
      final okClient = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.queryParameters['_limit'], '2');
        return http.Response(
          jsonEncode([
            {'id': 1, 'title': 'Buku A', 'body': 'Isi A'},
            {'id': 2, 'title': 'Buku B', 'body': 'Isi B'},
          ]),
          200,
        );
      });

      final okService = ReviewApiService(client: okClient);
      final reviews = await okService.fetchReviews(limit: 2);
      expect(reviews, hasLength(2));
      expect(reviews.first.bookTitle, 'Buku A');

      final failClient = MockClient((_) async => http.Response('Error', 500));
      final failService = ReviewApiService(client: failClient);
      await expectLater(
        failService.fetchReviews(),
        throwsA(isA<Exception>()),
      );
    });
  });
}
