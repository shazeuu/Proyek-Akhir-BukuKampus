import 'dart:async';

import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../storage/preferences_storage.dart';

/// Mengelola status autentikasi pengguna dengan dukungan Firebase Auth & sesi persisten.
class AuthState extends ChangeNotifier {
  AuthState([this._service, this._storage, this._firestore]) {
    final service = _service;
    if (service != null) {
      _applyUser(service.currentUser);
      _authSub = service.authStateChanges.listen((user) {
        if (_isRegistering) return;
        _applyUser(user);
        if (_isLoggedIn && _nim.isEmpty) {
          loadSavedNim();
        }
        notifyListeners();
      });
    }
  }

  static const String allowedEmailDomain = '@mahasiswa.ith.ac.id';
  static const String invalidCampusEmailMessage =
      'Gunakan email dengan format @mahasiswa.ith.ac.id';

  /// Memastikan alamat email memakai domain resmi @mahasiswa.ith.ac.id.
  static bool isValidCampusEmail(String email) {
    final normalized = email.trim().toLowerCase();
    if (!normalized.endsWith(allowedEmailDomain)) return false;
    final localPart = normalized.substring(
      0,
      normalized.length - allowedEmailDomain.length,
    );
    return localPart.isNotEmpty &&
        !localPart.contains('@') &&
        !RegExp(r'\s').hasMatch(localPart);
  }

  final AuthServiceBase? _service;
  final PreferencesStorage? _storage;
  final FirestoreServiceBase? _firestore;
  StreamSubscription<AuthUser?>? _authSub;

  bool _isLoggedIn = false;
  bool _isRegistering = false;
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
    if (!isValidCampusEmail(cleanEmail)) {
      _errorMessage = invalidCampusEmailMessage;
      notifyListeners();
      return false;
    }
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

    if (!isValidCampusEmail(cleanEmail)) {
      _errorMessage = invalidCampusEmailMessage;
      notifyListeners();
      return false;
    }

    if (_service == null) {
      final localUid = 'local_${cleanEmail.hashCode}';
      if (cleanNim.isNotEmpty) {
        await _storage?.saveUserNim(
          uid: localUid,
          email: cleanEmail,
          nim: cleanNim,
        );
      }
      _applyUser(null);
      _errorMessage = null;
      notifyListeners();
      return true;
    }

    _isRegistering = true;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final user = await _service.register(
        name: cleanName,
        email: cleanEmail,
        password: password,
      );
      if (cleanNim.isNotEmpty) {
        await _storage?.saveUserNim(
          uid: user.uid,
          email: user.email,
          nim: cleanNim,
        );
      }
      if (_firestore != null) {
        try {
          await _firestore.saveUserProfile(
            uid: user.uid,
            email: user.email,
            displayName: cleanName.isNotEmpty ? cleanName : user.displayName,
            nim: cleanNim,
          );
        } catch (e) {
          debugPrint('Gagal menyimpan profil awal ke Firestore: $e');
        }
      }
      await _service.signOut();
      _applyUser(null);
      return true;
    } catch (e) {
      _applyUser(null);
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isRegistering = false;
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> sendPasswordReset(String email) async {
    final cleanEmail = email.trim();
    if (!isValidCampusEmail(cleanEmail)) {
      _errorMessage = invalidCampusEmailMessage;
      notifyListeners();
      return false;
    }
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
