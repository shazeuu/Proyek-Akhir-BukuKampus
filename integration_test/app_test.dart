import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:buku_kampus/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Alur end-to-end BukuKampus: login, detail buku, dan 4 tab utama', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const BukuKampusApp());
    await tester.pumpAndSettle();

    // 1. Halaman Login tampil dan pengguna masuk
    expect(find.text('Selamat datang!'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('login_email')),
      'hadrian@mahasiswa.ith.ac.id',
    );
    await tester.enterText(
      find.byKey(const Key('login_password')),
      'rahasia123',
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('login_submit')));
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pumpAndSettle();

    // 2. Halaman utama tampil dengan 4 tab navigasi
    expect(find.byKey(const Key('main_nav_bar')), findsOneWidget);
    expect(find.text('Katalog'), findsOneWidget);
    expect(find.text('Bacaan'), findsOneWidget);
    expect(find.text('Ulasan'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);

    // 3. Buka Detail Buku dari katalog, simpan ke Riwayat, lalu kembali
    await tester.ensureVisible(find.text('Flutter Apprentice').first);
    await tester.tap(find.text('Flutter Apprentice').first);
    await tester.pumpAndSettle();
    expect(find.text('Detail Buku'), findsOneWidget);
    expect(find.byKey(const Key('detail_save_status')), findsOneWidget);

    await tester.ensureVisible(find.text('Simpan ke Riwayat'));
    await tester.tap(find.text('Simpan ke Riwayat'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();

    // 4. Navigasi ke tab Bacaan
    await tester.tap(find.text('Bacaan'));
    await tester.pumpAndSettle();
    expect(find.text('Riwayat Bacaan'), findsOneWidget);
    expect(find.text('Flutter Apprentice'), findsAtLeastNWidgets(1));

    // 5. Navigasi ke tab Ulasan
    await tester.tap(find.text('Ulasan'));
    await tester.pumpAndSettle();
    expect(find.text('Ulasan Buku'), findsOneWidget);
    expect(find.byKey(const Key('review_sync_button')), findsOneWidget);

    // 6. Navigasi ke tab Profil
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('hadrian@mahasiswa.ith.ac.id'), findsOneWidget);
    expect(find.byKey(const Key('profile_dark_mode_switch')), findsOneWidget);
  });
}
