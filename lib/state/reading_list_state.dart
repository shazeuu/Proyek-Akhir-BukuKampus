import 'package:flutter/foundation.dart';

import '../models/book.dart';
import '../models/reading_item.dart';
import '../services/firestore_service.dart';
import '../storage/local_database.dart';

/// Mengelola daftar bacaan pribadi mahasiswa serta filter status bacaan.
class ReadingListState extends ChangeNotifier {
  ReadingListState([this._db, this._firestore]);

  static const String statusSemua = 'semua';

  final LocalDatabase? _db;
  final FirestoreServiceBase? _firestore;

  String _uid = '';
  Stream<List<ReadingItem>>? _cloudStream;

  List<ReadingItem> _items = [
    ReadingItem(
      bookId: 'ol_flutter_apprentice',
      title: 'Flutter Apprentice',
      author: 'raywenderlich Team',
      publishYear: 2021,
      status: ReadingStatus.sedangDibaca,
      updatedAt: DateTime(2026, 12, 18, 9, 0),
      isSynced: true,
    ),
    ReadingItem(
      bookId: 'ol_sistem_basis_data',
      title: 'Pengantar Sistem Basis Data',
      author: 'Abdul Kadir',
      publishYear: 2020,
      status: ReadingStatus.inginDibaca,
      updatedAt: DateTime(2026, 12, 17, 14, 30),
      isSynced: true,
    ),
    ReadingItem(
      bookId: 'ol_clean_code',
      title: 'Clean Code',
      author: 'Robert C. Martin',
      publishYear: 2008,
      status: ReadingStatus.selesai,
      updatedAt: DateTime(2026, 12, 15, 20, 0),
      isSynced: true,
    ),
  ];

  String _selectedStatus = statusSemua;
  final Map<String, int> _lastChapterByBookId = {};

  String get selectedStatus => _selectedStatus;
  List<ReadingItem> get allItems => List.unmodifiable(_items);
  int get totalCount => _items.length;
  String get uid => _uid;
  Stream<List<ReadingItem>>? get cloudStream => _cloudStream;

  /// Mengikat stream Firestore ke [uid] pengguna aktif (kosong saat logout).
  void bindUser(String uid) {
    final cleanUid = uid.trim();
    if (cleanUid == _uid) return;
    _uid = cleanUid;
    if (_uid.isNotEmpty && _firestore != null) {
      _cloudStream = _firestore.watchReadingList(_uid).asBroadcastStream();
    } else {
      _cloudStream = null;
    }
    notifyListeners();
  }

  void _syncUpsert(ReadingItem item) {
    if (_uid.isEmpty || _firestore == null) return;
    _firestore.upsertReadingItem(_uid, item).catchError((_) {});
  }

  void _syncDelete(String bookId) {
    if (_uid.isEmpty || _firestore == null) return;
    _firestore.deleteReadingItem(_uid, bookId).catchError((_) {});
  }

  void _syncClear() {
    if (_uid.isEmpty || _firestore == null) return;
    _firestore.clearReadingList(_uid).catchError((_) {});
  }

  int getLastChapter(String bookId) => _lastChapterByBookId[bookId] ?? 0;

  void setLastChapter(String bookId, int chapterIndex) {
    if (_lastChapterByBookId[bookId] == chapterIndex) return;
    _lastChapterByBookId[bookId] = chapterIndex;
    notifyListeners();
  }

  List<ReadingItem> get filteredItems {
    if (_selectedStatus == statusSemua) {
      return List.unmodifiable(_items);
    }
    return List.unmodifiable(
      _items.where((item) => item.status == _selectedStatus),
    );
  }

  /// Memuat daftar bacaan dari SQLite saat aplikasi dimulai.
  Future<void> load() async {
    final db = _db;
    if (db == null) return;
    _items = await db.getReadingItems();
    notifyListeners();
  }

  int countByStatus(String status) {
    return _items.where((item) => item.status == status).length;
  }

  ReadingItem? findByBookId(String bookId) {
    for (final item in _items) {
      if (item.bookId == bookId) return item;
    }
    return null;
  }

  void setSelectedStatus(String status) {
    if (_selectedStatus == status) return;
    _selectedStatus = status;
    notifyListeners();
  }

  /// Menyimpan atau memperbarui buku pada daftar bacaan dengan [status].
  void saveBook(Book book, String status) {
    final idx = _items.indexWhere((item) => item.bookId == book.id);
    final ReadingItem saved;
    if (idx >= 0) {
      saved = _items[idx].copyWith(
        status: status,
        updatedAt: DateTime.now(),
        isSynced: false,
      );
      _items[idx] = saved;
    } else {
      saved = ReadingItem.fromBook(
        book,
        status: status,
        updatedAt: DateTime.now(),
        isSynced: false,
      );
      _items.insert(0, saved);
    }
    notifyListeners();
    _db?.upsertReadingItem(saved);
    _syncUpsert(saved);
  }

  void updateStatus(String bookId, String status) {
    final idx = _items.indexWhere((item) => item.bookId == bookId);
    if (idx < 0 || _items[idx].status == status) return;
    final updated = _items[idx].copyWith(
      status: status,
      updatedAt: DateTime.now(),
      isSynced: false,
    );
    _items[idx] = updated;
    notifyListeners();
    _db?.upsertReadingItem(updated);
    _syncUpsert(updated);
  }

  void removeBook(String bookId) {
    final before = _items.length;
    _items.removeWhere((item) => item.bookId == bookId);
    _lastChapterByBookId.remove(bookId);
    if (_items.length != before) {
      notifyListeners();
      _db?.deleteReadingItem(bookId);
      _syncDelete(bookId);
    }
  }

  /// Menghapus seluruh riwayat bacaan yang tersimpan.
  void clearAll() {
    if (_items.isEmpty && _lastChapterByBookId.isEmpty) return;
    _items.clear();
    _lastChapterByBookId.clear();
    _selectedStatus = statusSemua;
    notifyListeners();
    _db?.clearReadingItems();
    _syncClear();
  }
}
