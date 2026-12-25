import 'package:flutter/material.dart';

import '../storage/preferences_storage.dart';

/// Mengelola preferensi tampilan (mode gelap, tata letak grid) dan riwayat pencarian.
class ThemeState extends ChangeNotifier {
  ThemeState([this._storage]);

  final PreferencesStorage? _storage;

  bool _isDarkMode = false;
  bool _isGridView = false;
  String _boundUid = '';
  List<String> _searchHistory = [];
  DateTime _lastSeenNotificationAt = DateTime.now();
  DateTime? _clearedNotificationsAt;

  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;
  bool get isGridView => _isGridView;
  List<String> get searchHistory => List.unmodifiable(_searchHistory);
  DateTime get lastSeenNotificationAt => _lastSeenNotificationAt;
  DateTime? get clearedNotificationsAt => _clearedNotificationsAt;

  /// Memuat seluruh preferensi tersimpan dari penyimpanan lokal saat app dibuka.
  Future<void> load() async {
    final storage = _storage;
    if (storage == null) return;
    _isDarkMode = await storage.readDarkMode();
    _isGridView = await storage.readGridView();
    if (_boundUid.isNotEmpty) {
      _searchHistory = List.of(await storage.readSearchHistory(uid: _boundUid));
    } else {
      _searchHistory = [];
    }
    final savedSeenAt = await storage.readLastSeenNotificationAt();
    if (savedSeenAt != null) {
      _lastSeenNotificationAt = savedSeenAt;
    } else {
      // Saat pertama kali dijalankan, tandai aktivitas lama sudah dilihat agar titik merah tidak aktif terus.
      _lastSeenNotificationAt = DateTime.now();
      await storage.saveLastSeenNotificationAt(_lastSeenNotificationAt);
    }
    _clearedNotificationsAt = await storage.readClearedNotificationsAt();
    notifyListeners();
  }

  /// Menyimpan waktu terakhir halaman notifikasi dibuka agar titik merah hilang.
  void markNotificationsSeen([DateTime? latestActivityAt]) {
    final now = DateTime.now();
    final target = (latestActivityAt != null && latestActivityAt.isAfter(now))
        ? latestActivityAt
        : now;
    if (!target.isAfter(_lastSeenNotificationAt)) return;
    _lastSeenNotificationAt = target;
    notifyListeners();
    _storage?.saveLastSeenNotificationAt(target);
  }

  /// Menyembunyikan seluruh notifikasi lama tanpa menghapus buku atau ulasan.
  void clearNotifications([DateTime? latestActivityAt]) {
    final now = DateTime.now();
    final target = (latestActivityAt != null && latestActivityAt.isAfter(now))
        ? latestActivityAt
        : now;
    _clearedNotificationsAt = target;
    if (target.isAfter(_lastSeenNotificationAt)) {
      _lastSeenNotificationAt = target;
    }
    notifyListeners();
    _storage?.saveClearedNotificationsAt(target);
    _storage?.saveLastSeenNotificationAt(_lastSeenNotificationAt);
  }

  void setDarkMode(bool value) {
    if (_isDarkMode == value) return;
    _isDarkMode = value;
    notifyListeners();
    _storage?.saveDarkMode(value);
  }

  void setGridView(bool value) {
    if (_isGridView == value) return;
    _isGridView = value;
    notifyListeners();
    _storage?.saveGridView(value);
  }

  /// Mengikat riwayat pencarian ke akun aktif agar akun baru selalu mulai kosong.
  Future<void> bindUser(String uid) async {
    final cleanUid = uid.trim();
    if (cleanUid == _boundUid) return;
    _boundUid = cleanUid;
    _searchHistory = [];
    notifyListeners();
    final storage = _storage;
    if (cleanUid.isEmpty || storage == null) return;
    final saved = await storage.readSearchHistory(uid: cleanUid);
    if (_boundUid != cleanUid) return;
    _searchHistory = List.of(saved);
    notifyListeners();
  }

  void addSearchHistory(String keyword) {
    final trimmed = keyword.trim().toLowerCase();
    if (trimmed.isEmpty) return;
    _searchHistory.remove(trimmed);
    _searchHistory.insert(0, trimmed);
    if (_searchHistory.length > 8) {
      _searchHistory.removeLast();
    }
    notifyListeners();
    _storage?.saveSearchHistory(_searchHistory, uid: _boundUid);
  }

  void removeSearchHistory(String keyword) {
    if (_searchHistory.remove(keyword)) {
      notifyListeners();
      _storage?.saveSearchHistory(_searchHistory, uid: _boundUid);
    }
  }
}
