import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'auth_gate.dart';
import 'firebase_options.dart';
import 'state/auth_state.dart';
import 'state/catalog_state.dart';
import 'state/reading_list_state.dart';
import 'state/review_state.dart';
import 'state/theme_state.dart';
import 'utils/app_colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const BukuKampusApp());
}

class BukuKampusApp extends StatelessWidget {
  const BukuKampusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeState()),
        ChangeNotifierProvider(create: (_) => AuthState()),
        ChangeNotifierProvider(create: (_) => CatalogState()),
        ChangeNotifierProvider(create: (_) => ReadingListState()),
        ChangeNotifierProvider(create: (_) => ReviewState()),
      ],
      child: Builder(
        builder: (context) {
          final themeMode = context.select<ThemeState, ThemeMode>(
            (state) => state.themeMode,
          );

          return MaterialApp(
            title: 'BukuKampus',
            debugShowCheckedModeBanner: false,
            themeMode: themeMode,
            theme: ThemeData(
              useMaterial3: true,
              colorSchemeSeed: AppColors.primary,
              fontFamily: 'Poppins',
              scaffoldBackgroundColor: AppColors.background,
            ),
            darkTheme: ThemeData(
              brightness: Brightness.dark,
              useMaterial3: true,
              colorSchemeSeed: AppColors.primary,
              fontFamily: 'Poppins',
              scaffoldBackgroundColor: AppColors.darkBackground,
            ),
            home: const AuthGate(),
          );
        },
      ),
    );
  }
}
