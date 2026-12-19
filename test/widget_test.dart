import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:buku_kampus/main.dart';

void main() {
  testWidgets('Alur login, navigasi 4 tab, dan detail buku berjalan baik', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const BukuKampusApp());

    // Awalnya AuthGate menampilkan LoginPage
    expect(find.text('Selamat datang'), findsOneWidget);
    expect(find.text('Masuk ke BukuKampus'), findsOneWidget);
    expect(find.byKey(const Key('login_submit')), findsOneWidget);

    // Isi email & kata sandi valid lalu masuk
    await tester.enterText(
      find.byKey(const Key('login_email')),
      'hadrian@ith.ac.id',
    );
    await tester.enterText(
      find.byKey(const Key('login_password')),
      'rahasia123',
    );
    await tester.ensureVisible(find.byKey(const Key('login_submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pumpAndSettle();

    // MainShellPage tampil dengan 4 tab navigasi dan katalog buku
    expect(find.byKey(const Key('main_nav_bar')), findsOneWidget);
    expect(find.text('Katalog'), findsOneWidget);
    expect(find.text('Bacaan'), findsOneWidget);
    expect(find.text('Ulasan'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
    expect(find.text('Flutter Apprentice'), findsOneWidget);

    // Klik buku -> passing data objek Book ke BookDetailPage
    await tester.tap(find.text('Flutter Apprentice').first);
    await tester.pumpAndSettle();
    expect(find.text('Detail Buku'), findsOneWidget);
    expect(find.byKey(const Key('detail_save_status')), findsOneWidget);
  });
}
