import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'auth_gate.dart';
import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'services/firestore_service.dart';
import 'services/messaging_service.dart';
import 'services/open_library_service.dart';
import 'services/review_api_service.dart';
import 'state/auth_state.dart';
import 'state/catalog_state.dart';
import 'state/reading_list_state.dart';
import 'state/review_state.dart';
import 'state/theme_state.dart';
import 'storage/local_database.dart';
import 'storage/preferences_storage.dart';
import 'utils/app_colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
  final preferencesStorage = PreferencesStorage();
  final firestoreService = CloudFirestoreService();
  final authState = AuthState(
    FirebaseAuthService(),
    preferencesStorage,
    firestoreService,
  );
  final messagingService = MessagingService(
    messaging: FirebaseMessaging.instance,
    firestore: firestoreService,
    messengerKey: scaffoldMessengerKey,
  );
  final themeState = ThemeState(preferencesStorage);
  final readingListState = ReadingListState(
    LocalDatabase.instance,
    firestoreService,
  );
  final catalogState = CatalogState(
    api: OpenLibraryService(),
    db: LocalDatabase.instance,
  );
  final reviewState = ReviewState(
    api: ReviewApiService(),
    db: LocalDatabase.instance,
    firestore: firestoreService,
  );
  await Future.wait([
    themeState.load(),
    authState.loadSavedNim(),
    readingListState.load(),
    reviewState.load(),
    messagingService.initialize().catchError((_) {}),
  ]);

  String lastFetchedNimUid = '';

  void syncUserBinding() {
    final uid = authState.uid;
    themeState.bindUser(uid);
    readingListState.bindUser(uid);
    reviewState.bindUser(uid);
    messagingService.syncTokenForUser(uid);
    if (!authState.isLoggedIn || uid.isEmpty) {
      lastFetchedNimUid = '';
      return;
    }
    firestoreService
        .saveUserProfile(
          uid: uid,
          email: authState.email,
          displayName: authState.displayName,
          nim: authState.nim,
        )
        .catchError((Object e) {
          debugPrint('Gagal menyimpan profil ke Firestore: $e');
        });
    if (authState.nim.isEmpty && lastFetchedNimUid != uid) {
      lastFetchedNimUid = uid;
      firestoreService.fetchUserNim(uid).then((savedNim) {
        if (authState.uid == uid &&
            savedNim != null &&
            savedNim.trim().isNotEmpty) {
          authState.setNim(savedNim);
        }
      }).catchError((Object e) {
        debugPrint('Gagal memuat NIM dari Firestore: $e');
      });
    }
  }

  syncUserBinding();
  authState.addListener(syncUserBinding);
  runApp(
    BukuKampusApp(
      authState: authState,
      themeState: themeState,
      readingListState: readingListState,
      catalogState: catalogState,
      reviewState: reviewState,
      messagingService: messagingService,
      scaffoldMessengerKey: scaffoldMessengerKey,
    ),
  );
}

class BukuKampusApp extends StatelessWidget {
  const BukuKampusApp({
    super.key,
    this.authState,
    this.themeState,
    this.readingListState,
    this.catalogState,
    this.reviewState,
    this.messagingService,
    this.scaffoldMessengerKey,
  });

  final AuthState? authState;
  final ThemeState? themeState;
  final ReadingListState? readingListState;
  final CatalogState? catalogState;
  final ReviewState? reviewState;
  final MessagingService? messagingService;
  final GlobalKey<ScaffoldMessengerState>? scaffoldMessengerKey;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        if (themeState != null)
          ChangeNotifierProvider.value(value: themeState!)
        else
          ChangeNotifierProvider(create: (_) => ThemeState()),
        if (authState != null)
          ChangeNotifierProvider.value(value: authState!)
        else
          ChangeNotifierProvider(create: (_) => AuthState()),
        if (catalogState != null)
          ChangeNotifierProvider.value(value: catalogState!)
        else
          ChangeNotifierProvider(create: (_) => CatalogState()),
        if (readingListState != null)
          ChangeNotifierProvider.value(value: readingListState!)
        else
          ChangeNotifierProvider(create: (_) => ReadingListState()),
        if (reviewState != null)
          ChangeNotifierProvider.value(value: reviewState!)
        else
          ChangeNotifierProvider(create: (_) => ReviewState()),
        if (messagingService != null)
          ChangeNotifierProvider.value(value: messagingService!)
        else
          ChangeNotifierProvider(create: (_) => MessagingService()),
      ],
      child: Builder(
        builder: (context) {
          final themeMode = context.select<ThemeState, ThemeMode>(
            (state) => state.themeMode,
          );

          return MaterialApp(
            title: 'BukuKampus',
            scaffoldMessengerKey: scaffoldMessengerKey,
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
