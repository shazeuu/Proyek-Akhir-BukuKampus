import 'package:flutter/material.dart';

/// Mengelola preferensi tampilan (mode gelap, tata letak grid) dan riwayat pencarian.
class ThemeState extends ChangeNotifier {
  bool _isDarkMode = false;
  bool _isGridView = false;
  final List<String> _searchHistory = ['flutter', 'algoritma', 'basis data'];

  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;
  bool get isGridView => _isGridView;
  List<String> get searchHistory => List.unmodifiable(_searchHistory);

  void setDarkMode(bool value) {
    if (_isDarkMode == value) return;
    _isDarkMode = value;
    notifyListeners();
  }

  void setGridView(bool value) {
    if (_isGridView == value) return;
    _isGridView = value;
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
  }

  void removeSearchHistory(String keyword) {
    if (_searchHistory.remove(keyword)) {
      notifyListeners();
    }
  }
}
