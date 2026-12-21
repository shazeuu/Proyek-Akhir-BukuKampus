import 'package:flutter/material.dart';

import '../storage/preferences_storage.dart';

/// Mengelola preferensi tampilan (mode gelap, tata letak grid) dan riwayat pencarian.
class ThemeState extends ChangeNotifier {
  ThemeState([this._storage]);

  final PreferencesStorage? _storage;

  bool _isDarkMode = false;
  bool _isGridView = false;
  List<String> _searchHistory = ['flutter', 'algoritma', 'basis data'];

  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;
  bool get isGridView => _isGridView;
  List<String> get searchHistory => List.unmodifiable(_searchHistory);

  /// Memuat seluruh preferensi tersimpan dari penyimpanan lokal saat app dibuka.
  Future<void> load() async {
    final storage = _storage;
    if (storage == null) return;
    _isDarkMode = await storage.readDarkMode();
    _isGridView = await storage.readGridView();
    _searchHistory = List.of(await storage.readSearchHistory());
    notifyListeners();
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

  void addSearchHistory(String keyword) {
    final trimmed = keyword.trim().toLowerCase();
    if (trimmed.isEmpty) return;
    _searchHistory.remove(trimmed);
    _searchHistory.insert(0, trimmed);
    if (_searchHistory.length > 8) {
      _searchHistory.removeLast();
    }
    notifyListeners();
    _storage?.saveSearchHistory(_searchHistory);
  }

  void removeSearchHistory(String keyword) {
    if (_searchHistory.remove(keyword)) {
      notifyListeners();
      _storage?.saveSearchHistory(_searchHistory);
    }
  }
}
