import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/book_review.dart';
import '../models/reading_item.dart';

/// Kontrak layanan Cloud Firestore untuk produksi maupun pengujian unit.
abstract class FirestoreServiceBase {
  Future<void> saveUserProfile({
    required String uid,
    required String email,
    required String displayName,
    String nim = '',
  });

  Future<String?> fetchUserNim(String uid);

  Future<void> saveFcmToken({
    required String uid,
    required String token,
  });

  Stream<List<ReadingItem>> watchReadingList(String uid);
  Future<void> upsertReadingItem(String uid, ReadingItem item);
  Future<void> deleteReadingItem(String uid, String bookId);
  Future<void> clearReadingList(String uid);

  Stream<List<BookReview>> watchReviews(String uid);
  Future<void> upsertReview(String uid, BookReview review);
  Future<void> deleteReview(String uid, String reviewId);
  Future<void> clearReviews(String uid);
}

/// Implementasi Cloud Firestore dengan pemisahan data per pengguna (`users/{uid}`).
class CloudFirestoreService implements FirestoreServiceBase {
  CloudFirestoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) {
    return _firestore.collection('users').doc(uid);
  }

  CollectionReference<Map<String, dynamic>> _readingListCol(String uid) {
    return _userDoc(uid).collection('reading_list');
  }

  CollectionReference<Map<String, dynamic>> _reviewsCol(String uid) {
    return _userDoc(uid).collection('reviews');
  }

  @override
  Future<void> saveUserProfile({
    required String uid,
    required String email,
    required String displayName,
    String nim = '',
  }) async {
    final cleanNim = nim.trim();
    final data = <String, dynamic>{
      'email': email,
      'displayName': displayName,
      'updatedAt': DateTime.now().toIso8601String(),
    };
    if (cleanNim.isNotEmpty) {
      data['nim'] = cleanNim;
    }
    await _userDoc(uid).set(data, SetOptions(merge: true));
  }

  @override
  Future<String?> fetchUserNim(String uid) async {
    final snapshot = await _userDoc(uid).get();
    final value = snapshot.data()?['nim']?.toString().trim();
    if (value == null || value.isEmpty) return null;
    return value;
  }

  @override
  Future<void> saveFcmToken({
    required String uid,
    required String token,
  }) async {
    await _userDoc(uid).set(
      {
        'fcmToken': token,
        'fcmUpdatedAt': DateTime.now().toIso8601String(),
      },
      SetOptions(merge: true),
    );
  }

  @override
  Stream<List<ReadingItem>> watchReadingList(String uid) {
    return _readingListCol(uid)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map((doc) {
            final data = doc.data();
            return ReadingItem.fromMap({
              ...data,
              'bookId': data['bookId'] ?? doc.id,
              'isSynced': true,
            });
          }).toList(),
        );
  }

  @override
  Future<void> upsertReadingItem(String uid, ReadingItem item) async {
    await _readingListCol(uid).doc(item.bookId).set(
          item.toFirestoreMap(),
          SetOptions(merge: true),
        );
  }

  @override
  Future<void> deleteReadingItem(String uid, String bookId) async {
    await _readingListCol(uid).doc(bookId).delete();
  }

  @override
  Future<void> clearReadingList(String uid) async {
    final snapshot = await _readingListCol(uid).get();
    if (snapshot.docs.isEmpty) return;
    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  @override
  Stream<List<BookReview>> watchReviews(String uid) {
    return _reviewsCol(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map((doc) {
            final data = doc.data();
            return BookReview.fromMap({
              ...data,
              'id': doc.id,
              'isSynced': true,
            });
          }).toList(),
        );
  }

  @override
  Future<void> upsertReview(String uid, BookReview review) async {
    await _reviewsCol(uid).doc(review.id).set(
          review.toFirestoreMap(),
          SetOptions(merge: true),
        );
  }

  @override
  Future<void> deleteReview(String uid, String reviewId) async {
    await _reviewsCol(uid).doc(reviewId).delete();
  }

  @override
  Future<void> clearReviews(String uid) async {
    final snapshot = await _reviewsCol(uid).get();
    if (snapshot.docs.isEmpty) return;
    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
