import 'package:shared_preferences/shared_preferences.dart';

/// Menyimpan dan membaca preferensi lokal pengguna via shared_preferences.
class PreferencesStorage {
  static const String _keyDarkMode = 'is_dark_mode';
  static const String _keyGridView = 'is_grid_view';
  static const String _keySearchHistory = 'search_history';
  static const String _keyLastSeenNotificationAt = 'last_seen_notification_at';
  static const String _keyClearedNotificationsAt = 'cleared_notifications_at';

  Future<bool> readDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyDarkMode) ?? false;
  }

  Future<void> saveDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyDarkMode, value);
  }

  Future<bool> readGridView() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyGridView) ?? false;
  }

  Future<void> saveGridView(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyGridView, value);
  }

  Future<List<String>> readSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_keySearchHistory) ??
        const ['flutter', 'algoritma', 'basis data'];
  }

  Future<void> saveSearchHistory(List<String> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keySearchHistory, items);
  }

  Future<DateTime?> readLastSeenNotificationAt() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyLastSeenNotificationAt);
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  Future<void> saveLastSeenNotificationAt(DateTime time) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLastSeenNotificationAt, time.toIso8601String());
  }

  Future<DateTime?> readClearedNotificationsAt() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyClearedNotificationsAt);
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  Future<void> saveClearedNotificationsAt(DateTime time) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyClearedNotificationsAt, time.toIso8601String());
  }
}
