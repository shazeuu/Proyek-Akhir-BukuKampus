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
      final savedSeenAt =
          await storage.readLastSeenNotificationAt(uid: _boundUid);
      if (savedSeenAt != null) {
        _lastSeenNotificationAt = savedSeenAt;
      } else {
        // Saat pertama kali dijalankan, tandai aktivitas lama sudah dilihat agar titik merah tidak aktif terus.
        _lastSeenNotificationAt = DateTime.now();
        await storage.saveLastSeenNotificationAt(
          _lastSeenNotificationAt,
          uid: _boundUid,
        );
      }
      _clearedNotificationsAt =
          await storage.readClearedNotificationsAt(uid: _boundUid);
    } else {
      _searchHistory = [];
      _lastSeenNotificationAt = DateTime.now();
      _clearedNotificationsAt = null;
    }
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
    _storage?.saveLastSeenNotificationAt(target, uid: _boundUid);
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
    _storage?.saveClearedNotificationsAt(target, uid: _boundUid);
    _storage?.saveLastSeenNotificationAt(
      _lastSeenNotificationAt,
      uid: _boundUid,
    );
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

  /// Mengikat riwayat pencarian dan status notifikasi ke akun aktif.
  Future<void> bindUser(String uid) async {
    final cleanUid = uid.trim();
    if (cleanUid == _boundUid) return;
    _boundUid = cleanUid;
    _searchHistory = [];
    _clearedNotificationsAt = null;
    _lastSeenNotificationAt = DateTime.now();
    notifyListeners();
    final storage = _storage;
    if (cleanUid.isEmpty || storage == null) return;
    final savedHistory = await storage.readSearchHistory(uid: cleanUid);
    final savedSeenAt = await storage.readLastSeenNotificationAt(uid: cleanUid);
    final savedClearedAt =
        await storage.readClearedNotificationsAt(uid: cleanUid);
    if (_boundUid != cleanUid) return;
    _searchHistory = List.of(savedHistory);
    if (savedSeenAt != null) {
      _lastSeenNotificationAt = savedSeenAt;
    } else {
      await storage.saveLastSeenNotificationAt(
        _lastSeenNotificationAt,
        uid: cleanUid,
      );
    }
    _clearedNotificationsAt = savedClearedAt;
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
