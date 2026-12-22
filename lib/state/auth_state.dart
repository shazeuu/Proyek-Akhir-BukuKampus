import 'dart:async';

import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';

/// Mengelola status autentikasi pengguna dengan dukungan Firebase Auth & sesi persisten.
class AuthState extends ChangeNotifier {
  AuthState([this._service]) {
    final service = _service;
    if (service != null) {
      _applyUser(service.currentUser);
      _authSub = service.authStateChanges.listen((user) {
        _applyUser(user);
        notifyListeners();
      });
    }
  }

  final AuthServiceBase? _service;
  StreamSubscription<AuthUser?>? _authSub;

  bool _isLoggedIn = false;
  String _uid = '';
  String _email = '';
  String _displayName = '';
  String _nim = '';
  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoggedIn => _isLoggedIn;
  String get uid => _uid;
  String get email => _email;
  String get displayName => _displayName;
  String get nim => _nim;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Menghasilkan inisial maksimal 2 huruf untuk avatar profil.
  String get initials {
    final source = _displayName.trim().isNotEmpty
        ? _displayName.trim()
        : _email.trim();
    if (source.isEmpty) return 'BK';
    final parts = source
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return source.substring(0, source.length >= 2 ? 2 : 1).toUpperCase();
  }

  void _applyUser(AuthUser? user) {
    if (user == null) {
      _isLoggedIn = false;
      _uid = '';
      _email = '';
      _displayName = '';
      _nim = '';
      return;
    }

    _isLoggedIn = true;
    _uid = user.uid;
    _email = user.email;
    if (user.displayName.trim().isNotEmpty) {
      _displayName = user.displayName.trim();
    } else if (_displayName.trim().isEmpty) {
      _displayName = user.email.contains('@')
          ? user.email.split('@').first
          : user.email;
    }
  }

  Future<bool> login({
    required String email,
    String password = '',
  }) async {
    final cleanEmail = email.trim();
    if (_service == null) {
      _uid = 'local_${cleanEmail.hashCode}';
      _email = cleanEmail;
      _displayName = cleanEmail.contains('@')
          ? cleanEmail.split('@').first
          : cleanEmail;
      _isLoggedIn = true;
      _errorMessage = null;
      notifyListeners();
      return true;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final user = await _service.signIn(email: cleanEmail, password: password);
      _applyUser(user);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    String password = '',
    String nim = '',
  }) async {
    final cleanName = name.trim();
    final cleanEmail = email.trim();
    final cleanNim = nim.trim();

    if (_service == null) {
      _uid = 'local_${cleanEmail.hashCode}';
      _displayName = cleanName;
      _email = cleanEmail;
      _nim = cleanNim;
      _isLoggedIn = true;
      _errorMessage = null;
      notifyListeners();
      return true;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final user = await _service.register(
        name: cleanName,
        email: cleanEmail,
        password: password,
      );
      _nim = cleanNim;
      _applyUser(user);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> sendPasswordReset(String email) async {
    final cleanEmail = email.trim();
    if (_service == null) {
      return true;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _service.sendPasswordResetEmail(cleanEmail);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    if (_service != null) {
      await _service.signOut();
    }
    _isLoggedIn = false;
    _uid = '';
    _email = '';
    _displayName = '';
    _nim = '';
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
