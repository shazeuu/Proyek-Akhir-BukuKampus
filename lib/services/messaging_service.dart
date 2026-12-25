import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import '../firebase_options.dart';
import 'firestore_service.dart';

/// Handler top-level wajib FCM untuk menangani pesan saat aplikasi di background/terminated.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  debugPrint(
    'FCM Background: ${message.notification?.title ?? message.messageId}',
  );
}

/// Model ringan untuk mencatat notifikasi push yang diterima aplikasi.
class PushMessage {
  const PushMessage({
    required this.title,
    required this.body,
    required this.receivedAt,
    required this.source,
  });

  final String title;
  final String body;
  final DateTime receivedAt;
  final String source;
}

/// Layanan Firebase Cloud Messaging (izin, token perangkat, dan 3 kondisi notifikasi).
class MessagingService extends ChangeNotifier {
  MessagingService({
    this._messaging,
    this._firestore,
    this._messengerKey,
  });

  final FirebaseMessaging? _messaging;
  final FirestoreServiceBase? _firestore;
  final GlobalKey<ScaffoldMessengerState>? _messengerKey;

  String? _token;
  AuthorizationStatus _permissionStatus = AuthorizationStatus.notDetermined;
  String _uid = '';
  final List<PushMessage> _receivedMessages = [];

  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onOpenedAppSub;
  StreamSubscription<String>? _tokenRefreshSub;

  String? get token => _token;
  AuthorizationStatus get permissionStatus => _permissionStatus;
  List<PushMessage> get receivedMessages => List.unmodifiable(_receivedMessages);

  /// Menghapus seluruh riwayat pesan push yang tampil di halaman notifikasi.
  void clearMessages() {
    if (_receivedMessages.isEmpty) return;
    _receivedMessages.clear();
    notifyListeners();
  }

  /// Meminta izin notifikasi, mengambil token FCM, dan memasang listener 3 kondisi pesan.
  Future<void> initialize() async {
    final messaging = _messaging;
    if (messaging == null) return;

    final settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    _permissionStatus = settings.authorizationStatus;

    _tokenRefreshSub = messaging.onRegistered.listen((newToken) {
      _token = newToken;
      debugPrint('FCM Token: $newToken');
      _persistToken();
      notifyListeners();
    });

    try {
      await messaging.register();
    } catch (e) {
      debugPrint('Gagal mendaftarkan token FCM: $e');
    }

    // Kondisi 1: Foreground (aplikasi sedang terbuka di layar)
    _onMessageSub = FirebaseMessaging.onMessage.listen(
      (msg) => _handleMessage(msg, source: 'Foreground', showBanner: true),
    );

    // Kondisi 2: Background (pengguna mengetuk notifikasi untuk kembali ke aplikasi)
    _onOpenedAppSub = FirebaseMessaging.onMessageOpenedApp.listen(
      (msg) => _handleMessage(msg, source: 'Background', showBanner: true),
    );

    // Kondisi 3: Terminated (aplikasi dibuka dari notifikasi saat sebelumnya tertutup penuh)
    final initialMsg = await messaging.getInitialMessage();
    if (initialMsg != null) {
      _handleMessage(initialMsg, source: 'Terminated', showBanner: true);
    }

    notifyListeners();
  }

  /// Menyimpan token FCM ke dokumen `users/{uid}` di Firestore setiap user login.
  void syncTokenForUser(String uid) {
    final cleanUid = uid.trim();
    if (cleanUid != _uid) {
      _uid = cleanUid;
      if (_receivedMessages.isNotEmpty) {
        _receivedMessages.clear();
        notifyListeners();
      }
    }
    if (_uid.isNotEmpty) {
      _persistToken();
    }
  }

  void _persistToken() {
    final currentToken = _token;
    if (_uid.isEmpty ||
        currentToken == null ||
        currentToken.isEmpty ||
        _firestore == null) {
      return;
    }
    _firestore
        .saveFcmToken(uid: _uid, token: currentToken)
        .catchError((_) {});
  }

  void _handleMessage(
    RemoteMessage message, {
    required String source,
    bool showBanner = false,
  }) {
    final title = message.notification?.title ??
        message.data['title']?.toString() ??
        'Notifikasi BukuKampus';
    final body = message.notification?.body ??
        message.data['body']?.toString() ??
        'Ada pembaruan baru untuk bacaanmu.';

    _receivedMessages.insert(
      0,
      PushMessage(
        title: title,
        body: body,
        receivedAt: DateTime.now(),
        source: source,
      ),
    );
    notifyListeners();

    if (showBanner) {
      _messengerKey?.currentState?.showSnackBar(
        SnackBar(
          content: Text('$title: $body'),
        ),
      );
    }
  }

  @override
  void dispose() {
    _onMessageSub?.cancel();
    _onOpenedAppSub?.cancel();
    _tokenRefreshSub?.cancel();
    super.dispose();
  }
}
