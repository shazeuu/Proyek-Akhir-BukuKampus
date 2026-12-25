import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:buku_kampus/models/book.dart';
import 'package:buku_kampus/models/book_review.dart';
import 'package:buku_kampus/pages/review_page.dart';
import 'package:buku_kampus/pages/write_review_page.dart';
import 'package:buku_kampus/state/catalog_state.dart';
import 'package:buku_kampus/state/review_state.dart';

import '../helpers/fakes.dart';

void main() {
  testWidgets('ReviewPage menampilkan tombol Sync & status Terkirim, WriteReviewPage membatasi pilihan buku', (
    WidgetTester tester,
  ) async {
    final fakeFirestore = FakeFirestoreService();
    addTearDown(fakeFirestore.dispose);

    final reviewState = ReviewState(firestore: fakeFirestore);
    addTearDown(reviewState.dispose);
    reviewState.bindUser('uid_review_widget');
    await fakeFirestore.upsertReview(
      'uid_review_widget',
      BookReview(
        id: 'rev_widget_1',
        bookId: 'ol_flutter_apprentice',
        bookTitle: 'Flutter Apprentice',
        content: '[Bab 1]\nPenjelasan widget mudah diikuti.',
        createdAt: DateTime(2026, 12, 22, 10, 0),
        isSynced: true,
      ),
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => CatalogState()),
          ChangeNotifierProvider.value(value: reviewState),
        ],
        child: const MaterialApp(home: ReviewPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('review_sync_button')), findsOneWidget);
    expect(find.text('Terkirim'), findsAtLeastNWidgets(1));

    const targetBook = Book(
      id: 'ol_khusus',
      title: 'Buku Khusus Ulasan',
      author: 'Penulis Khusus',
      publishYear: 2026,
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => CatalogState()),
          ChangeNotifierProvider.value(value: reviewState),
        ],
        child: const MaterialApp(
          home: WriteReviewPage(initialBook: targetBook),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Buku Khusus Ulasan'), findsOneWidget);
    expect(find.text('Clean Code'), findsNothing);

    await tester.ensureVisible(
      find.byKey(const Key('write_review_submit_button')),
    );
    await tester.tap(find.byKey(const Key('write_review_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Isi ulasan wajib diisi'), findsOneWidget);
  });
}
