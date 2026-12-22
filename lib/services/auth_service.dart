import 'package:firebase_auth/firebase_auth.dart';

/// Model pengguna terautentikasi yang ringan agar mudah diuji dengan fake.
class AuthUser {
  const AuthUser({
    required this.uid,
    required this.email,
    this.displayName = '',
  });

  final String uid;
  final String email;
  final String displayName;
}

/// Kontrak layanan autentikasi untuk produksi maupun pengujian unit.
abstract class AuthServiceBase {
  AuthUser? get currentUser;
  Stream<AuthUser?> get authStateChanges;

  Future<AuthUser> signIn({
    required String email,
    required String password,
  });

  Future<AuthUser> register({
    required String name,
    required String email,
    required String password,
  });

  Future<void> sendPasswordResetEmail(String email);

  Future<void> signOut();
}

/// Implementasi autentikasi berbasis Firebase Authentication (Email & Password).
class FirebaseAuthService implements AuthServiceBase {
  FirebaseAuthService({FirebaseAuth? auth})
      : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  AuthUser? _mapUser(User? user) {
    if (user == null) return null;
    return AuthUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? '',
    );
  }

  @override
  AuthUser? get currentUser => _mapUser(_auth.currentUser);

  @override
  Stream<AuthUser?> get authStateChanges =>
      _auth.authStateChanges().map(_mapUser);

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = _mapUser(credential.user);
      if (user == null) {
        throw Exception('Gagal membaca data akun setelah masuk.');
      }
      return user;
    } on FirebaseAuthException catch (e) {
      throw Exception(_friendlyMessage(e.code));
    }
  }

  @override
  Future<AuthUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw Exception('Gagal membuat akun baru.');
      }
      final cleanName = name.trim();
      if (cleanName.isNotEmpty) {
        await user.updateDisplayName(cleanName);
      }
      return AuthUser(
        uid: user.uid,
        email: user.email ?? email.trim(),
        displayName: cleanName.isNotEmpty ? cleanName : (user.displayName ?? ''),
      );
    } on FirebaseAuthException catch (e) {
      throw Exception(_friendlyMessage(e.code));
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw Exception(_friendlyMessage(e.code));
    }
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
  }

  String _friendlyMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Akun dengan email tersebut belum terdaftar.';
      case 'wrong-password':
        return 'Kata sandi yang Anda masukkan salah.';
      case 'invalid-credential':
        return 'Email atau kata sandi tidak valid.';
      case 'email-already-in-use':
        return 'Email ini sudah terdaftar. Silakan masuk.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah (minimal 6 karakter).';
      case 'invalid-email':
        return 'Format alamat email tidak valid.';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Silakan coba beberapa saat lagi.';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet. Periksa jaringan Anda.';
      default:
        return 'Autentikasi gagal ($code). Silakan coba lagi.';
    }
  }
}
