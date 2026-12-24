import 'dart:async';

import 'package:buku_kampus/models/book_review.dart';
import 'package:buku_kampus/models/reading_item.dart';
import 'package:buku_kampus/services/auth_service.dart';
import 'package:buku_kampus/services/firestore_service.dart';

/// Implementasi fake AuthServiceBase di memori untuk pengujian unit & widget.
class FakeAuthService implements AuthServiceBase {
  FakeAuthService({AuthUser? initialUser}) : _currentUser = initialUser;

  AuthUser? _currentUser;
  bool shouldFail = false;
  String failureMessage = 'Autentikasi gagal (fake).';
  String? lastResetEmail;

  final StreamController<AuthUser?> _authController =
      StreamController<AuthUser?>.broadcast();

  @override
  AuthUser? get currentUser => _currentUser;

  @override
  Stream<AuthUser?> get authStateChanges => _authController.stream;

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    if (shouldFail) {
      throw Exception(failureMessage);
    }
    final user = AuthUser(
      uid: 'uid_${email.trim().toLowerCase()}',
      email: email.trim(),
      displayName: email.trim().split('@').first,
    );
    _currentUser = user;
    _authController.add(user);
    return user;
  }

  @override
  Future<AuthUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (shouldFail) {
      throw Exception(failureMessage);
    }
    final user = AuthUser(
      uid: 'uid_${email.trim().toLowerCase()}',
      email: email.trim(),
      displayName: name.trim(),
    );
    _currentUser = user;
    _authController.add(user);
    return user;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    if (shouldFail) {
      throw Exception(failureMessage);
    }
    lastResetEmail = email.trim();
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
    _authController.add(null);
  }

  void dispose() {
    _authController.close();
  }
}

/// Implementasi fake FirestoreServiceBase di memori dengan dukungan stream realtime.
class FakeFirestoreService implements FirestoreServiceBase {
  final Map<String, Map<String, dynamic>> profiles = {};
  final Map<String, String> fcmTokens = {};
  final Map<String, Map<String, ReadingItem>> readingLists = {};
  final Map<String, Map<String, BookReview>> reviews = {};

  final Map<String, StreamController<List<ReadingItem>>> _readingControllers =
      {};
  final Map<String, StreamController<List<BookReview>>> _reviewControllers = {};

  StreamController<List<ReadingItem>> _readingController(String uid) {
    return _readingControllers.putIfAbsent(
      uid,
      () => StreamController<List<ReadingItem>>.broadcast(),
    );
  }

  StreamController<List<BookReview>> _reviewController(String uid) {
    return _reviewControllers.putIfAbsent(
      uid,
      () => StreamController<List<BookReview>>.broadcast(),
    );
  }

  List<ReadingItem> _sortedReadingList(String uid) {
    final list = (readingLists[uid] ?? const {}).values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  List<BookReview> _sortedReviews(String uid) {
    final list = (reviews[uid] ?? const {}).values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  void emitReadingList(String uid) {
    _readingController(uid).add(_sortedReadingList(uid));
  }

  void emitReviews(String uid) {
    _reviewController(uid).add(_sortedReviews(uid));
  }

  @override
  Future<void> saveUserProfile({
    required String uid,
    required String email,
    required String displayName,
    String nim = '',
  }) async {
    final cleanNim = nim.trim();
    profiles[uid] = {
      ...?profiles[uid],
      'email': email,
      'displayName': displayName,
      if (cleanNim.isNotEmpty) 'nim': cleanNim,
      'updatedAt': DateTime.now().toIso8601String(),
    };
  }

  @override
  Future<String?> fetchUserNim(String uid) async {
    final value = profiles[uid]?['nim']?.toString().trim();
    if (value == null || value.isEmpty) return null;
    return value;
  }

  @override
  Future<void> saveFcmToken({
    required String uid,
    required String token,
  }) async {
    fcmTokens[uid] = token;
    profiles[uid] = {
      ...?profiles[uid],
      'fcmToken': token,
      'fcmUpdatedAt': DateTime.now().toIso8601String(),
    };
  }

  @override
  Stream<List<ReadingItem>> watchReadingList(String uid) async* {
    yield _sortedReadingList(uid);
    yield* _readingController(uid).stream;
  }

  @override
  Future<void> upsertReadingItem(String uid, ReadingItem item) async {
    final bucket = readingLists.putIfAbsent(uid, () => {});
    bucket[item.bookId] = item.copyWith(isSynced: true);
    emitReadingList(uid);
  }

  @override
  Future<void> deleteReadingItem(String uid, String bookId) async {
    readingLists[uid]?.remove(bookId);
    emitReadingList(uid);
  }

  @override
  Future<void> clearReadingList(String uid) async {
    readingLists[uid]?.clear();
    emitReadingList(uid);
  }

  @override
  Stream<List<BookReview>> watchReviews(String uid) async* {
    yield _sortedReviews(uid);
    yield* _reviewController(uid).stream;
  }

  @override
  Future<void> upsertReview(String uid, BookReview review) async {
    final bucket = reviews.putIfAbsent(uid, () => {});
    bucket[review.id] = review.copyWith(isSynced: true);
    emitReviews(uid);
  }

  @override
  Future<void> deleteReview(String uid, String reviewId) async {
    reviews[uid]?.remove(reviewId);
    emitReviews(uid);
  }

  @override
  Future<void> clearReviews(String uid) async {
    reviews[uid]?.clear();
    emitReviews(uid);
  }

  void dispose() {
    for (final c in _readingControllers.values) {
      c.close();
    }
    for (final c in _reviewControllers.values) {
      c.close();
    }
  }
}
