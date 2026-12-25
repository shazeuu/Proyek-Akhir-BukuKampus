import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:buku_kampus/pages/login_page.dart';
import 'package:buku_kampus/state/auth_state.dart';

import '../helpers/fakes.dart';

void main() {
  testWidgets('LoginPage memvalidasi form kosong dan beralih ke mode Daftar Akun', (
    WidgetTester tester,
  ) async {
    final fakeAuth = FakeAuthService();
    final authState = AuthState(fakeAuth);
    addTearDown(() {
      authState.dispose();
      fakeAuth.dispose();
    });

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: authState,
        child: const MaterialApp(home: LoginPage()),
      ),
    );

    // Submit saat kosong memunculkan pesan validasi
    await tester.ensureVisible(find.byKey(const Key('login_submit')));
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pumpAndSettle();

    expect(find.text('Email wajib diisi'), findsOneWidget);
    expect(find.text('Kata sandi wajib diisi'), findsOneWidget);

    // Beralih ke mode Daftar Akun
    await tester.ensureVisible(find.byKey(const Key('login_register_link')));
    await tester.tap(find.byKey(const Key('login_register_link')));
    await tester.pumpAndSettle();

    expect(find.text('Buat Akun'), findsOneWidget);
    expect(find.byKey(const Key('login_name')), findsOneWidget);
  });

  testWidgets('Daftar akun menampilkan SnackBar dan kembali ke tab Masuk tanpa auto-login', (
    WidgetTester tester,
  ) async {
    final fakeAuth = FakeAuthService();
    final authState = AuthState(fakeAuth);
    addTearDown(() {
      authState.dispose();
      fakeAuth.dispose();
    });

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: authState,
        child: const MaterialApp(home: LoginPage()),
      ),
    );

    // Pindah ke mode Daftar Akun
    await tester.ensureVisible(find.byKey(const Key('login_register_link')));
    await tester.tap(find.byKey(const Key('login_register_link')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('login_name')),
      'Siti Rahmadani',
    );
    await tester.enterText(
      find.byKey(const Key('login_nim')),
      '241011061',
    );
    await tester.enterText(
      find.byKey(const Key('login_email')),
      'ama@mahasiswa.ith.ac.id',
    );
    await tester.enterText(
      find.byKey(const Key('login_password')),
      'rahasia123',
    );

    await tester.ensureVisible(find.byKey(const Key('login_submit')));
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pumpAndSettle();

    expect(authState.isLoggedIn, isFalse);
    expect(
      find.text(
        'Akun berhasil didaftarkan! Silakan masuk menggunakan akun baru Anda.',
      ),
      findsOneWidget,
    );
    final emailField = tester.widget<TextFormField>(
      find.byKey(const Key('login_email')),
    );
    expect(emailField.controller?.text, 'ama@mahasiswa.ith.ac.id');
    expect(
      find.descendant(
        of: find.byKey(const Key('login_submit')),
        matching: find.text('Masuk'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('LoginPage menolak email non-kampus saat masuk dan daftar dengan pesan error', (
    WidgetTester tester,
  ) async {
    final fakeAuth = FakeAuthService();
    final authState = AuthState(fakeAuth);
    addTearDown(() {
      authState.dispose();
      fakeAuth.dispose();
    });

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: authState,
        child: const MaterialApp(home: LoginPage()),
      ),
    );

    // Uji mode Masuk
    await tester.enterText(
      find.byKey(const Key('login_email')),
      'bukan.kampus@gmail.com',
    );
    await tester.enterText(
      find.byKey(const Key('login_password')),
      'rahasia123',
    );
    await tester.ensureVisible(find.byKey(const Key('login_submit')));
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pumpAndSettle();

    expect(authState.isLoggedIn, isFalse);
    expect(
      find.text(AuthState.invalidCampusEmailMessage),
      findsAtLeastNWidgets(1),
    );

    // Uji mode Daftar Akun
    await tester.ensureVisible(find.byKey(const Key('login_register_link')));
    await tester.tap(find.byKey(const Key('login_register_link')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('login_name')),
      'Siti Rahmadani',
    );
    await tester.enterText(
      find.byKey(const Key('login_nim')),
      '241011061',
    );
    await tester.enterText(
      find.byKey(const Key('login_email')),
      'bukan.kampus@gmail.com',
    );
    await tester.enterText(
      find.byKey(const Key('login_password')),
      'rahasia123',
    );
    await tester.ensureVisible(find.byKey(const Key('login_submit')));
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pumpAndSettle();

    expect(authState.isLoggedIn, isFalse);
    expect(
      find.text(AuthState.invalidCampusEmailMessage),
      findsAtLeastNWidgets(1),
    );
  });
}
