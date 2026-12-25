import 'package:shared_preferences/shared_preferences.dart';

/// Menyimpan dan membaca preferensi lokal pengguna via shared_preferences.
class PreferencesStorage {
  static const String _keyDarkMode = 'is_dark_mode';
  static const String _keyGridView = 'is_grid_view';
  static const String _keySearchHistory = 'search_history';
  static const String _keyLastSeenNotificationAt = 'last_seen_notification_at';
  static const String _keyClearedNotificationsAt = 'cleared_notifications_at';
  static const String _keyUserNimPrefix = 'user_nim_';
  static const String _keyUserNimEmailPrefix = 'user_nim_email_';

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

  String _scopedKey(String baseKey, String uid) {
    final cleanUid = uid.trim();
    return cleanUid.isEmpty ? baseKey : '${baseKey}_$cleanUid';
  }

  Future<List<String>> readSearchHistory({String uid = ''}) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_scopedKey(_keySearchHistory, uid)) ?? const [];
  }

  Future<void> saveSearchHistory(List<String> items, {String uid = ''}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_scopedKey(_keySearchHistory, uid), items);
  }

  Future<DateTime?> readLastSeenNotificationAt({String uid = ''}) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_scopedKey(_keyLastSeenNotificationAt, uid));
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  Future<void> saveLastSeenNotificationAt(
    DateTime time, {
    String uid = '',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _scopedKey(_keyLastSeenNotificationAt, uid),
      time.toIso8601String(),
    );
  }

  Future<DateTime?> readClearedNotificationsAt({String uid = ''}) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_scopedKey(_keyClearedNotificationsAt, uid));
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  Future<void> saveClearedNotificationsAt(
    DateTime time, {
    String uid = '',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _scopedKey(_keyClearedNotificationsAt, uid),
      time.toIso8601String(),
    );
  }

  Future<void> saveUserNim({
    required String uid,
    required String email,
    required String nim,
  }) async {
    final cleanNim = nim.trim();
    if (cleanNim.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final cleanUid = uid.trim();
    final cleanEmail = email.trim().toLowerCase();
    if (cleanUid.isNotEmpty) {
      await prefs.setString('$_keyUserNimPrefix$cleanUid', cleanNim);
    }
    if (cleanEmail.isNotEmpty) {
      await prefs.setString('$_keyUserNimEmailPrefix$cleanEmail', cleanNim);
    }
  }

  Future<String?> readUserNim({
    required String uid,
    String email = '',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final cleanUid = uid.trim();
    if (cleanUid.isNotEmpty) {
      final byUid = prefs.getString('$_keyUserNimPrefix$cleanUid')?.trim();
      if (byUid != null && byUid.isNotEmpty) return byUid;
    }
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail.isNotEmpty) {
      final byEmail =
          prefs.getString('$_keyUserNimEmailPrefix$cleanEmail')?.trim();
      if (byEmail != null && byEmail.isNotEmpty) return byEmail;
    }
    return null;
  }
}
