import 'dart:async';

import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';
import '../storage/preferences_storage.dart';

/// Mengelola status autentikasi pengguna dengan dukungan Firebase Auth & sesi persisten.
class AuthState extends ChangeNotifier {
  AuthState([this._service, this._storage]) {
    final service = _service;
    if (service != null) {
      _applyUser(service.currentUser);
      _authSub = service.authStateChanges.listen((user) {
        _applyUser(user);
        if (_isLoggedIn && _nim.isEmpty) {
          loadSavedNim();
        }
        notifyListeners();
      });
    }
  }

  final AuthServiceBase? _service;
  final PreferencesStorage? _storage;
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

  /// Menyimpan nilai NIM pengguna yang dimuat dari Cloud Firestore atau penyimpanan lokal.
  void setNim(String value) {
    final clean = value.trim();
    if (clean == _nim) return;
    _nim = clean;
    if (clean.isNotEmpty && (_uid.isNotEmpty || _email.isNotEmpty)) {
      _storage?.saveUserNim(uid: _uid, email: _email, nim: clean);
    }
    notifyListeners();
  }

  /// Memuat NIM tersimpan di perangkat untuk akun yang sedang login.
  Future<void> loadSavedNim() async {
    final storage = _storage;
    if (storage == null || !_isLoggedIn || (_uid.isEmpty && _email.isEmpty)) {
      return;
    }
    if (_nim.isNotEmpty) return;
    final targetUid = _uid;
    final saved = await storage.readUserNim(uid: _uid, email: _email);
    if (saved != null && saved.isNotEmpty && _uid == targetUid && _nim.isEmpty) {
      _nim = saved;
      notifyListeners();
    }
  }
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
      await loadSavedNim();
      notifyListeners();
      return true;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final user = await _service.signIn(email: cleanEmail, password: password);
      _applyUser(user);
      await loadSavedNim();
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
      await _storage?.saveUserNim(uid: _uid, email: _email, nim: cleanNim);
      notifyListeners();
      return true;
    }

    _isLoading = true;
    _errorMessage = null;
    _nim = cleanNim;
    notifyListeners();
    try {
      final user = await _service.register(
        name: cleanName,
        email: cleanEmail,
        password: password,
      );
      _applyUser(user);
      if (cleanNim.isNotEmpty) {
        _nim = cleanNim;
        await _storage?.saveUserNim(
          uid: user.uid,
          email: user.email,
          nim: cleanNim,
        );
      }
      return true;
    } catch (e) {
      _nim = '';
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
