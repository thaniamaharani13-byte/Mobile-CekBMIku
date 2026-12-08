import 'dart:async';
import 'dart:io' show Platform;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'api_client.dart';
import 'api_config.dart';
import 'bmi_reminder_service.dart';

/// Push notification lewat Firebase Cloud Messaging (FCM).
///
/// Bekerja saat aplikasi di latar belakang maupun tertutup total: pesan dari
/// server ditampilkan sistem Android langsung. Bila Firebase belum disiapkan
/// (tidak ada google-services.json) atau bukan Android, semuanya dilewati
/// diam-diam dan aplikasi tetap memakai notifikasi dalam aplikasi seperti biasa.
class PushService {
  PushService._();
  static final PushService instance = PushService._();

  /// Harus sama dengan channel_id yang dikirim backend.
  static const channelId = 'cekbmiku_new_articles';

  bool _initialized = false;
  bool _ready = false;
  bool _loggedIn = false;
  bool _permissionAsked = false;
  String? _token;
  String? _registeredToken;
  String? _registeredSession;
  bool _syncing = false;
  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onOpenedSub;
  StreamSubscription<String>? _onRefreshSub;

  /// true bila Firebase siap dan perangkat sudah punya token push.
  bool get active => _ready && _token != null &&
      _registeredToken == _token && _registeredSession == ApiClient.instance.token &&
      _loggedIn;

  /// Siapkan Firebase. Aman dipanggil sekali saat aplikasi mulai.
  ///
  /// [onForegroundMessage]: pesan tiba saat aplikasi sedang dibuka.
  /// [onOpen]: pengguna mengetuk notifikasi push (data = isi `data` dari server).
  Future<void> init({
    required VoidCallback onForegroundMessage,
    required void Function(Map<String, dynamic> data) onOpen,
  }) async {
    if (_initialized) return;
    _initialized = true;
    if (!ApiConfig.enabled || kIsWeb || !Platform.isAndroid) return;

    try {
      if (Firebase.apps.isEmpty) await Firebase.initializeApp();
      debugPrint('CEKBMI PUSH: Firebase siap (${Firebase.app().options.projectId})');
    } catch (error) {
      _initialized = false;
      debugPrint('CEKBMI PUSH: Firebase belum siap ($error). Push dilewati.');
      return;
    }

    try {
      // Channel dibuat lebih dulu agar push berprioritas tinggi tampil sebagai pop-up.
      await FlutterLocalNotificationsPlugin()
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(const AndroidNotificationChannel(
            channelId,
            'Artikel Kesehatan Baru',
            description: 'Kabar artikel baru dari admin CekBMIKu',
            importance: Importance.high,
          ));

      final messaging = FirebaseMessaging.instance;
      _token = await messaging.getToken();
      _ready = true;

      _onRefreshSub = messaging.onTokenRefresh.listen((token) {
        _token = token;
        _registeredToken = null;
        unawaited(_sync());
      });
      _onMessageSub = FirebaseMessaging.onMessage.listen((message) {
        if (!_loggedIn) return;
        final notification = message.notification;
        final title = notification?.title ?? message.data['title']?.toString();
        final body = notification?.body ?? message.data['body']?.toString();
        if (title != null && body != null) {
          unawaited(BmiReminderService.instance.showNow(
            id: (message.messageId ?? DateTime.now().toIso8601String()).hashCode & 0x3fffffff,
            title: title,
            body: body,
          ));
        }
        onForegroundMessage();
      });
      _onOpenedSub = FirebaseMessaging.onMessageOpenedApp.listen((message) {
        onOpen(Map<String, dynamic>.from(message.data));
      });

      // Aplikasi dibuka dengan mengetuk push saat tertutup total.
      final initial = await messaging.getInitialMessage();
      if (initial != null) onOpen(Map<String, dynamic>.from(initial.data));

      await setLoggedIn(_loggedIn);
    } catch (error) {
      _ready = false;
      _initialized = false;
      await dispose();
      debugPrint('CEKBMI PUSH: gagal menyiapkan push ($error)');
    }
  }

  /// Dipanggil saat pengguna masuk (true) atau keluar (false).
  Future<void> setLoggedIn(bool value) async {
    _loggedIn = value;
    if (!_ready) return; // init() akan memanggil _sync() setelah siap.

    if (value) {
      if (!_permissionAsked) {
        _permissionAsked = true;
        try {
          final permission = await FirebaseMessaging.instance.requestPermission();
          debugPrint('CEKBMI PUSH: izin ${permission.authorizationStatus}');
        } catch (_) {}
      }
      await _sync();
    } else {
      final token = _registeredToken;
      _registeredToken = null;
      _registeredSession = null;
      if (token != null) {
        try {
          await ApiClient.instance.post('/device-tokens/revoke', {'token': token});
        } catch (_) {
          // Gagal pun tidak masalah: token dipindah ke akun berikutnya saat login,
          // dan token mati dibersihkan server saat pengiriman gagal.
        }
      }
    }
  }

  Future<void> _sync() async {
    final token = _token;
    final session = ApiClient.instance.token;
    if (!_ready || !_loggedIn || token == null || session == null || _syncing ||
        (token == _registeredToken && session == _registeredSession)) {
      return;
    }
    _syncing = true;
    try {
      await ApiClient.instance.post(
        '/device-tokens',
        {'token': token, 'platform': 'android'},
      );
      if (_loggedIn && ApiClient.instance.token == session && _token == token) {
        _registeredToken = token;
        _registeredSession = session;
        debugPrint('CEKBMI PUSH: token perangkat berhasil terdaftar');
      }
    } catch (error) {
      debugPrint('CEKBMI PUSH: token belum terkirim ke server ($error)');
    } finally {
      _syncing = false;
    }
  }

  Future<void> dispose() async {
    await _onMessageSub?.cancel();
    await _onOpenedSub?.cancel();
    await _onRefreshSub?.cancel();
  }
}
