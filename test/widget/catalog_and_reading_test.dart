import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

import 'package:buku_kampus/models/reading_item.dart';
import 'package:buku_kampus/pages/catalog_page.dart';
import 'package:buku_kampus/pages/reading_list_page.dart';
import 'package:buku_kampus/services/messaging_service.dart';
import 'package:buku_kampus/services/open_library_service.dart';
import 'package:buku_kampus/state/auth_state.dart';
import 'package:buku_kampus/state/catalog_state.dart';
import 'package:buku_kampus/state/reading_list_state.dart';
import 'package:buku_kampus/state/review_state.dart';
import 'package:buku_kampus/state/theme_state.dart';

import '../helpers/fakes.dart';

void main() {
  testWidgets('CatalogPage Reset Pencarian & Filter mengembalikan katalog awal', (
    WidgetTester tester,
  ) async {
    final mockClient = MockClient(
      (_) async => http.Response(jsonEncode({'docs': []}), 200),
    );
    final catalogState = CatalogState(
      api: OpenLibraryService(client: mockClient),
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeState()),
          ChangeNotifierProvider(create: (_) => AuthState()),
          ChangeNotifierProvider.value(value: catalogState),
          ChangeNotifierProvider(create: (_) => ReadingListState()),
          ChangeNotifierProvider(create: (_) => ReviewState()),
          ChangeNotifierProvider(create: (_) => MessagingService()),
        ],
        child: const MaterialApp(home: CatalogPage()),
      ),
    );

    await tester.enterText(
      find.byKey(const Key('catalog_search_field')),
      'zzzzqqqq99999',
    );
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(
      find.text('Buku tidak ditemukan untuk filter atau pencarian ini.'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('Reset Pencarian & Filter'));
    await tester.tap(find.text('Reset Pencarian & Filter'));
    await tester.pumpAndSettle();

    expect(find.text('Flutter Apprentice'), findsAtLeastNWidgets(1));
  });

  testWidgets('ReadingListPage menampilkan data realtime dari FakeFirestoreService dan filter status', (
    WidgetTester tester,
  ) async {
    final fakeFirestore = FakeFirestoreService();
    addTearDown(fakeFirestore.dispose);

    final readingState = ReadingListState(null, fakeFirestore);
    readingState.bindUser('uid_widget');

    await fakeFirestore.upsertReadingItem(
      'uid_widget',
      ReadingItem(
        bookId: 'ol_stream_1',
        title: 'Buku Realtime Cloud',
        author: 'Penulis Cloud',
        publishYear: 2026,
        status: ReadingStatus.selesai,
        updatedAt: DateTime(2026, 12, 22, 10, 0),
      ),
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeState()),
          ChangeNotifierProvider(create: (_) => AuthState()),
          ChangeNotifierProvider(create: (_) => CatalogState()),
          ChangeNotifierProvider.value(value: readingState),
          ChangeNotifierProvider(create: (_) => ReviewState()),
          ChangeNotifierProvider(create: (_) => MessagingService()),
        ],
        child: const MaterialApp(home: ReadingListPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Buku Realtime Cloud'), findsOneWidget);

    // Filter ke Sedang Dibaca -> buku berstatus Selesai tidak ditampilkan
    await tester.tap(find.text('Sedang Dibaca'));
    await tester.pumpAndSettle();
    expect(find.text('Buku Realtime Cloud'), findsNothing);
    expect(find.text('Belum ada buku pada kategori ini.'), findsOneWidget);
  });
}
