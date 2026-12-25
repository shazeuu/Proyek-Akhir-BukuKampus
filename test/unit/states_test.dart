import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:buku_kampus/models/book.dart';
import 'package:buku_kampus/models/reading_item.dart';
import 'package:buku_kampus/services/open_library_service.dart';
import 'package:buku_kampus/services/review_api_service.dart';
import 'package:buku_kampus/state/auth_state.dart';
import 'package:buku_kampus/state/catalog_state.dart';
import 'package:buku_kampus/state/reading_list_state.dart';
import 'package:buku_kampus/state/review_state.dart';
import 'package:buku_kampus/state/theme_state.dart';
import 'package:buku_kampus/storage/preferences_storage.dart';

import '../helpers/fakes.dart';

void main() {
  group('State (Provider ChangeNotifier) Tests', () {
    test('AuthState login sukses, login gagal, dan logout dengan FakeAuthService', () async {
      final fakeAuth = FakeAuthService();
      final state = AuthState(fakeAuth);
      addTearDown(() {
        state.dispose();
        fakeAuth.dispose();
      });

      final ok = await state.login(
        email: 'hadrian@mahasiswa.ith.ac.id',
        password: 'password123',
      );
      expect(ok, isTrue);
      expect(state.isLoggedIn, isTrue);
      expect(state.uid, 'uid_hadrian@mahasiswa.ith.ac.id');
      expect(state.initials, isNotEmpty);

      fakeAuth.shouldFail = true;
      fakeAuth.failureMessage = 'Kata sandi salah.';
      final failed = await state.login(
        email: 'hadrian@mahasiswa.ith.ac.id',
        password: 'salah',
      );
      expect(failed, isFalse);
      expect(state.errorMessage, 'Kata sandi salah.');

      await state.logout();
      expect(state.isLoggedIn, isFalse);
      expect(state.uid, isEmpty);
    });

    test('AuthState menyimpan dan memulihkan NIM setelah logout dan login ulang', () async {
      SharedPreferences.setMockInitialValues({});
      final fakeAuth = FakeAuthService();
      final storage = PreferencesStorage();
      final state = AuthState(fakeAuth, storage);
      addTearDown(() {
        state.dispose();
        fakeAuth.dispose();
      });

      final registered = await state.register(
        name: 'Siti Rahmadani',
        email: 'ama@mahasiswa.ith.ac.id',
        password: 'password123',
        nim: '241011061',
      );
      expect(registered, isTrue);
      expect(state.isLoggedIn, isFalse);
      expect(state.nim, isEmpty);

      final firstLogin = await state.login(
        email: 'ama@mahasiswa.ith.ac.id',
        password: 'password123',
      );
      expect(firstLogin, isTrue);
      expect(state.nim, '241011061');

      await state.logout();
      expect(state.nim, isEmpty);

      final loggedIn = await state.login(
        email: 'ama@mahasiswa.ith.ac.id',
        password: 'password123',
      );
      expect(loggedIn, isTrue);
      expect(state.nim, '241011061');
    });

    test('AuthState menolak pendaftaran dan login selain email @mahasiswa.ith.ac.id', () async {
      final fakeAuth = FakeAuthService();
      final state = AuthState(fakeAuth);
      addTearDown(() {
        state.dispose();
        fakeAuth.dispose();
      });

      final badRegister = await state.register(
        name: 'Pengguna Luar',
        email: 'bukan.kampus@gmail.com',
        password: 'password123',
        nim: '241011099',
      );
      expect(badRegister, isFalse);
      expect(state.errorMessage, AuthState.invalidCampusEmailMessage);
      expect(state.isLoggedIn, isFalse);

      final badDomainRegister = await state.register(
        name: 'Pengguna Luar',
        email: 'user@ith.ac.id',
        password: 'password123',
        nim: '241011099',
      );
      expect(badDomainRegister, isFalse);
      expect(state.errorMessage, AuthState.invalidCampusEmailMessage);

      final badLogin = await state.login(
        email: 'bukan.kampus@gmail.com',
        password: 'password123',
      );
      expect(badLogin, isFalse);
      expect(state.errorMessage, AuthState.invalidCampusEmailMessage);
      expect(state.isLoggedIn, isFalse);

      final badLocalPart = await state.login(
        email: '@mahasiswa.ith.ac.id',
        password: 'password123',
      );
      expect(badLocalPart, isFalse);
      expect(state.errorMessage, AuthState.invalidCampusEmailMessage);

      final badReset = await state.sendPasswordReset('bukan.kampus@gmail.com');
      expect(badReset, isFalse);
      expect(state.errorMessage, AuthState.invalidCampusEmailMessage);
    });

    test('ReadingListState menyinkronkan save, updateStatus, dan remove ke FakeFirestoreService', () async {
      final fakeFirestore = FakeFirestoreService();
      addTearDown(fakeFirestore.dispose);

      final state = ReadingListState(null, fakeFirestore);
      state.bindUser('uid_test');

      const book = Book(
        id: 'ol_unit_test',
        title: 'Unit Testing in Dart',
        author: 'Tim BukuKampus',
        publishYear: 2026,
      );
      state.saveBook(book, ReadingStatus.inginDibaca);
      await Future<void>.delayed(Duration.zero);

      expect(fakeFirestore.readingLists['uid_test']?['ol_unit_test']?.status,
          ReadingStatus.inginDibaca);

      state.updateStatus('ol_unit_test', ReadingStatus.sedangDibaca);
      await Future<void>.delayed(Duration.zero);
      expect(fakeFirestore.readingLists['uid_test']?['ol_unit_test']?.status,
          ReadingStatus.sedangDibaca);

      state.setSelectedStatus(ReadingStatus.sedangDibaca);
      expect(
        state.filteredItems.any((item) => item.bookId == 'ol_unit_test'),
        isTrue,
      );

      state.removeBook('ol_unit_test');
      await Future<void>.delayed(Duration.zero);
      expect(
        fakeFirestore.readingLists['uid_test']?.containsKey('ol_unit_test'),
        isFalse,
      );
    });

    test('ReviewState addReview online/offline, updateReview, dan deleteReview bekerja baik', () async {
      final fakeFirestore = FakeFirestoreService();
      addTearDown(fakeFirestore.dispose);

      var failApi = false;
      final client = MockClient((request) async {
        if (failApi) return http.Response('Offline', 500);
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'id': 99,
            'title': body['title'],
            'body': body['body'],
            'bookId': body['bookId'],
          }),
          201,
        );
      });

      final state = ReviewState(
        api: ReviewApiService(client: client),
        firestore: fakeFirestore,
      );
      state.bindUser('uid_rev');

      // Online: tersinkron & tersimpan ke fake Firestore
      final onlineOk = await state.addReview(
        bookId: 'ol_1',
        bookTitle: 'Buku Online',
        content: '[Bab 1]\nBagus sekali.',
      );
      expect(onlineOk, isTrue);
      final onlineReview = state.reviews.first;
      expect(onlineReview.isSynced, isTrue);
      expect(fakeFirestore.reviews['uid_rev']?.containsKey(onlineReview.id), isTrue);

      // Update saat offline -> kembali menjadi draf lokal (isSynced: false)
      failApi = true;
      final updateOk = await state.updateReview(
        id: onlineReview.id,
        bookId: 'ol_1',
        bookTitle: 'Buku Online',
        content: '[Bab 2]\nDiubah saat offline.',
      );
      expect(updateOk, isFalse);
      expect(state.reviews.first.isSynced, isFalse);
      expect(state.pendingCount, 1);

      // Delete menghapus dari state dan fake Firestore
      await state.deleteReview(onlineReview.id);
      await Future<void>.delayed(Duration.zero);
      expect(state.reviews.any((r) => r.id == onlineReview.id), isFalse);
      expect(fakeFirestore.reviews['uid_rev']?.containsKey(onlineReview.id), isFalse);
    });

    test('ThemeState toggle mode gelap, grid, dan deduplikasi riwayat pencarian', () {
      final state = ThemeState();
      expect(state.isDarkMode, isFalse);
      expect(state.isGridView, isFalse);
      expect(state.searchHistory, isEmpty);

      state.setDarkMode(true);
      state.setGridView(true);
      expect(state.isDarkMode, isTrue);
      expect(state.isGridView, isTrue);

      state.addSearchHistory('Algoritma');
      state.addSearchHistory('clean code');
      state.addSearchHistory('algoritma');
      expect(state.searchHistory.first, 'algoritma');
      expect(
        state.searchHistory.where((h) => h == 'algoritma').length,
        1,
      );
      expect(state.searchHistory, ['algoritma', 'clean code']);
    });

    test('ThemeState memisahkan riwayat pencarian per akun dan kosong untuk akun baru', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = PreferencesStorage();
      final state = ThemeState(storage);
      addTearDown(state.dispose);

      // Akun A mulai kosong lalu menambah riwayat pencarian
      await state.bindUser('uid_a');
      expect(state.searchHistory, isEmpty);
      state.addSearchHistory('flutter');
      await Future<void>.delayed(Duration.zero);
      expect(state.searchHistory, ['flutter']);

      // Akun B (akun baru) harus kosong dan tidak mewarisi riwayat Akun A
      await state.bindUser('uid_b');
      expect(state.searchHistory, isEmpty);

      // Kembali ke Akun A memulihkan riwayat Akun A
      await state.bindUser('uid_a');
      expect(state.searchHistory, ['flutter']);

      // Logout mengosongkan riwayat di memori
      await state.bindUser('');
      expect(state.searchHistory, isEmpty);
    });

    test('ReviewState dan ReadingListState mulai kosong tanpa ulasan atau bacaan bawaan', () {
      final reviewState = ReviewState();
      final readingState = ReadingListState();
      addTearDown(() {
        reviewState.dispose();
        readingState.dispose();
      });

      expect(reviewState.reviews, isEmpty);
      expect(reviewState.reviewsForBook('ol_flutter_apprentice'), isEmpty);
      expect(reviewState.reviewsForBook('ol_clean_code'), isEmpty);
      expect(readingState.allItems, isEmpty);
    });

    test('ReadingListState memulihkan daftar bacaan dari cloudStream setelah logout dan login ulang', () async {
      final fakeFirestore = FakeFirestoreService();
      addTearDown(fakeFirestore.dispose);

      final state = ReadingListState(null, fakeFirestore);
      addTearDown(state.dispose);

      await fakeFirestore.upsertReadingItem(
        'uid_a',
        ReadingItem(
          bookId: 'ol_restore',
          title: 'Buku Tersinkron Cloud',
          author: 'Penulis Uji',
          publishYear: 2026,
          status: ReadingStatus.sedangDibaca,
          updatedAt: DateTime(2026, 12, 25, 10, 0),
          isSynced: true,
        ),
      );

      state.bindUser('uid_a');
      await Future<void>.delayed(Duration.zero);
      expect(state.allItems.any((item) => item.bookId == 'ol_restore'), isTrue);

      // Logout mengosongkan memori lokal
      state.bindUser('');
      expect(state.allItems, isEmpty);

      // Login ulang memulihkan daftar bacaan dari Firestore
      state.bindUser('uid_a');
      await Future<void>.delayed(Duration.zero);
      expect(state.allItems.any((item) => item.bookId == 'ol_restore'), isTrue);
    });

    test('ThemeState memisahkan status hapus notifikasi per akun', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = PreferencesStorage();
      final state = ThemeState(storage);
      addTearDown(state.dispose);

      final clearedTime = DateTime.now();
      await state.bindUser('uid_a');
      state.clearNotifications(clearedTime);
      await Future<void>.delayed(Duration.zero);
      final savedA = state.clearedNotificationsAt;
      expect(savedA, isNotNull);

      // Akun B tidak ikut mewarisi waktu hapus notifikasi milik Akun A
      await state.bindUser('uid_b');
      expect(state.clearedNotificationsAt, isNull);

      // Kembali ke Akun A memulihkan waktu hapus Akun A
      await state.bindUser('uid_a');
      expect(state.clearedNotificationsAt, savedA);
    });

    test('CatalogState pencarian via OpenLibraryService dan clearSearch mengembalikan katalog awal', () async {
      final client = MockClient(
        (_) async => http.Response(
          jsonEncode({
            'docs': [
              {
                'key': '/works/OL99W',
                'title': 'Refactoring',
                'author_name': ['Martin Fowler'],
                'first_publish_year': 2018,
              },
            ],
          }),
          200,
        ),
      );

      final state = CatalogState(api: OpenLibraryService(client: client));
      expect(state.query, isEmpty);
      expect(state.isFromCache, isFalse);
      expect(state.cacheNotice, isNull);
      expect(state.books.any((b) => b.title == 'Flutter Apprentice'), isTrue);
      expect(state.books.any((b) => b.title == 'Clean Code'), isTrue);

      final results = await state.search('refactoring');
      expect(results, hasLength(1));
      expect(state.books.first.title, 'Refactoring');

      state.clearSearch();
      expect(state.query, isEmpty);
      expect(state.searchFuture, isNull);
      expect(state.books.any((b) => b.title == 'Flutter Apprentice'), isTrue);
    });
  });
}
