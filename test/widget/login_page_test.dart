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
}
