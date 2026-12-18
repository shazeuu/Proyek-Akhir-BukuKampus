import 'package:flutter/foundation.dart';

/// Mengelola status autentikasi pengguna sementara sebelum integrasi Firebase Auth.
class AuthState extends ChangeNotifier {
  bool _isLoggedIn = false;
  String _email = '';
  String _displayName = '';

  bool get isLoggedIn => _isLoggedIn;
  String get email => _email;
  String get displayName => _displayName;

  /// Menghasilkan inisial maksimal 2 huruf untuk avatar profil.
  String get initials {
    final source = _displayName.trim().isNotEmpty
        ? _displayName.trim()
        : _email.trim();
    if (source.isEmpty) return 'BK';
    final parts = source.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return source.substring(0, source.length >= 2 ? 2 : 1).toUpperCase();
  }

  void login({required String email}) {
    final cleanEmail = email.trim();
    _email = cleanEmail;
    _displayName = cleanEmail.contains('@')
        ? cleanEmail.split('@').first
        : cleanEmail;
    _isLoggedIn = true;
    notifyListeners();
  }

  void register({required String name, required String email}) {
    _displayName = name.trim();
    _email = email.trim();
    _isLoggedIn = true;
    notifyListeners();
  }

  void logout() {
    _isLoggedIn = false;
    _email = '';
    _displayName = '';
    notifyListeners();
  }
}
