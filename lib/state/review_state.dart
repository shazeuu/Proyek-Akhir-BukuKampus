import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/book_review.dart';
import '../services/firestore_service.dart';
import '../services/review_api_service.dart';
import '../storage/local_database.dart';

/// Mengelola daftar catatan ulasan pribadi per buku dengan SQLite offline-first, REST API, dan Firestore.
class ReviewState extends ChangeNotifier {
  ReviewState({
    this._api,
    this._db,
    this._firestore,
  });

  final ReviewApiService? _api;
  final LocalDatabase? _db;
  final FirestoreServiceBase? _firestore;

  String _uid = '';
  Stream<List<BookReview>>? _cloudStream;
  StreamSubscription<List<BookReview>>? _cloudSub;

  final List<BookReview> _reviews = [];

  bool _isSyncing = false;

  List<BookReview> get reviews => List.unmodifiable(_reviews);
  int get totalCount => _reviews.length;
  int get pendingCount => _reviews.where((r) => !r.isSynced).length;
  bool get isSyncing => _isSyncing;
  String get uid => _uid;
  Stream<List<BookReview>>? get cloudStream => _cloudStream;

  /// Mengikat stream Firestore ulasan ke [uid] pengguna aktif (kosong saat logout).
  void bindUser(String uid) {
    final cleanUid = uid.trim();
    if (cleanUid == _uid) return;
    _cloudSub?.cancel();
    _cloudSub = null;
    _uid = cleanUid;
    _reviews.clear();
    if (_uid.isNotEmpty && _firestore != null) {
      _cloudStream = _firestore.watchReviews(_uid).asBroadcastStream();
      _cloudSub = _cloudStream!.listen((cloudItems) {
        final cloudIds = cloudItems.map((e) => e.id).toSet();
        final unsyncedLocal = _reviews
            .where((r) => !r.isSynced && !cloudIds.contains(r.id))
            .toList();
        _reviews
          ..clear()
          ..addAll(unsyncedLocal)
          ..addAll(cloudItems);
        notifyListeners();
      });
    } else {
      _cloudStream = null;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _cloudSub?.cancel();
    super.dispose();
  }

  List<BookReview> reviewsForBook(String bookId) {
    return List.unmodifiable(
      _reviews.where((r) => r.bookId == bookId),
    );
  }

  /// Memuat ulasan yang tersimpan di tabel SQLite `review_drafts`.
  Future<void> load() async {
    if (_db == null) return;
    final saved = await _db.getReviews();
    _reviews
      ..clear()
      ..addAll(saved);
    notifyListeners();
  }

  /// Menyimpan ulasan secara lokal terlebih dahulu, lalu mencoba mengirim ke REST API.
  /// Mengembalikan `true` jika berhasil tersinkron ke server, atau `false` jika tersimpan sebagai draf lokal.
  Future<bool> addReview({
    required String bookId,
    required String bookTitle,
    required String content,
  }) async {
    final cleanTitle = bookTitle.trim();
    final cleanContent = content.trim();
    if (cleanTitle.isEmpty || cleanContent.isEmpty) return false;

    final now = DateTime.now();
    var draft = BookReview(
      id: 'rev_${now.microsecondsSinceEpoch}',
      bookId: bookId.trim().isEmpty ? 'general' : bookId.trim(),
      bookTitle: cleanTitle,
      content: cleanContent,
      createdAt: now,
      isSynced: false,
    );

    int? rowId;
    if (_db != null) {
      rowId = await _db.insertReview(draft);
      draft = draft.copyWith(id: rowId.toString());
    }

    _reviews.insert(0, draft);
    notifyListeners();

    if (_api == null) return false;

    try {
      await _api.postReview(draft);
      if (rowId != null && _db != null) {
        await _db.markReviewSynced(rowId);
      }
      final syncedReview = draft.copyWith(isSynced: true);
      final idx = _reviews.indexWhere((r) => r.id == draft.id);
      if (idx != -1) {
        _reviews[idx] = syncedReview;
      }
      if (_uid.isNotEmpty && _firestore != null) {
        try {
          await _firestore.upsertReview(_uid, syncedReview);
        } catch (_) {}
      }
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Mengirim ulang seluruh draf ulasan lokal yang belum tersinkron (`is_synced = 0`).
  Future<int> syncPendingReviews() async {
    if (_isSyncing || _api == null || _db == null) return 0;

    _isSyncing = true;
    notifyListeners();

    var syncedCount = 0;
    try {
      final pending = await _db.getPendingReviews();
      for (final item in pending) {
        try {
          await _api.postReview(item);
          final intId = int.tryParse(item.id);
          if (intId != null) {
            await _db.markReviewSynced(intId);
          }
          final syncedItem = item.copyWith(isSynced: true);
          final idx = _reviews.indexWhere((r) => r.id == item.id);
          if (idx != -1) {
            _reviews[idx] = syncedItem;
          }
          if (_uid.isNotEmpty && _firestore != null) {
            try {
              await _firestore.upsertReview(_uid, syncedItem);
            } catch (_) {}
          }
          syncedCount++;
        } catch (_) {
          // Biarkan item tetap berstatus draf lokal agar dapat dicoba lagi.
        }
      }
    } finally {
      _isSyncing = false;
      notifyListeners();
    }

    return syncedCount;
  }

  /// Memperbarui isi ulasan di memori dan SQLite, lalu mencoba menyinkronkan ke REST API.
  /// Mengembalikan `true` jika berhasil tersinkron, atau `false` jika tersimpan sebagai draf lokal.
  Future<bool> updateReview({
    required String id,
    required String bookId,
    required String bookTitle,
    required String content,
  }) async {
    final cleanTitle = bookTitle.trim();
    final cleanContent = content.trim();
    if (cleanTitle.isEmpty || cleanContent.isEmpty) return false;

    final idx = _reviews.indexWhere((r) => r.id == id);
    if (idx == -1) return false;

    final updated = _reviews[idx].copyWith(
      bookId: bookId.trim().isEmpty ? _reviews[idx].bookId : bookId.trim(),
      bookTitle: cleanTitle,
      content: cleanContent,
      isSynced: false,
    );
    _reviews[idx] = updated;
    notifyListeners();

    final intId = int.tryParse(id);
    if (_db != null && intId != null) {
      await _db.updateReview(intId, updated);
    }

    if (_api == null) return false;

    try {
      await _api.postReview(updated);
      if (_db != null && intId != null) {
        await _db.markReviewSynced(intId);
      }
      final syncedUpdated = updated.copyWith(isSynced: true);
      final currentIdx = _reviews.indexWhere((r) => r.id == id);
      if (currentIdx != -1) {
        _reviews[currentIdx] = syncedUpdated;
      }
      if (_uid.isNotEmpty && _firestore != null) {
        try {
          await _firestore.upsertReview(_uid, syncedUpdated);
        } catch (_) {}
      }
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Menghapus ulasan dari daftar memori dan tabel SQLite `review_drafts`.
  Future<void> deleteReview(String id) async {
    final before = _reviews.length;
    _reviews.removeWhere((r) => r.id == id);
    if (_reviews.length != before) {
      notifyListeners();
    }

    if (_db != null) {
      final intId = int.tryParse(id);
      if (intId != null) {
        await _db.deleteReviewById(intId);
      }
    }

    if (_uid.isNotEmpty && _firestore != null) {
      _firestore.deleteReview(_uid, id).catchError((_) {});
    }
  }

  /// Menghapus seluruh ulasan pribadi yang tersimpan.
  void clearAll() {
    if (_reviews.isEmpty) return;
    _reviews.clear();
    notifyListeners();
    _db?.clearReviews();
    if (_uid.isNotEmpty && _firestore != null) {
      _firestore.clearReviews(_uid).catchError((_) {});
    }
  }
}
