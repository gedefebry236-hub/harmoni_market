import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../firebase_options.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
}

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const String androidChannelId = 'harmoni_market_messages';
  static const String androidChannelName = 'Pesan dan Notifikasi';
  static const String androidChannelDescription =
      'Notifikasi pesan baru dan pembaruan iklan Harmoni Market';

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _androidChannel =
      AndroidNotificationChannel(
    androidChannelId,
    androidChannelName,
    description: androidChannelDescription,
    importance: Importance.high,
  );

  GlobalKey<NavigatorState>? _navigatorKey;
  StreamSubscription<String>? _tokenRefreshSubscription;
  StreamSubscription<RemoteMessage>? _foregroundSubscription;
  StreamSubscription<RemoteMessage>? _openedAppSubscription;
  RemoteMessage? _pendingMessage;
  String? _activeUserId;
  bool _initialized = false;

  Future<void> init({GlobalKey<NavigatorState>? navigatorKey}) async {
    _navigatorKey = navigatorKey;
    if (_initialized) {
      return;
    }

    final messaging = FirebaseMessaging.instance;

    await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    await messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const darwinSettings = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
    );

    await _localNotifications.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: _onLocalNotificationTap,
    );

    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(_androidChannel);
    await androidPlugin?.requestNotificationsPermission();

    _foregroundSubscription =
        FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    _openedAppSubscription =
        FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageNavigation);

    _pendingMessage = await messaging.getInitialMessage();
    _initialized = true;
  }

  void handlePendingNavigation() {
    final message = _pendingMessage;
    if (message == null) {
      return;
    }
    _pendingMessage = null;
    _handleMessageNavigation(message);
  }

  Future<void> syncDeviceToken(String userId) async {
    final trimmedUserId = userId.trim();
    if (trimmedUserId.isEmpty || Firebase.apps.isEmpty) {
      return;
    }
    _activeUserId = trimmedUserId;

    try {
      final messaging = FirebaseMessaging.instance;
      final token = await messaging.getToken();
      if (token != null && token.isNotEmpty) {
        await _upsertToken(userId: trimmedUserId, token: token);
      }

      await _tokenRefreshSubscription?.cancel();
      _tokenRefreshSubscription = messaging.onTokenRefresh.listen(
        (newToken) async {
          final currentUserId = _activeUserId;
          if (currentUserId == null || newToken.isEmpty) {
            return;
          }
          await _upsertToken(userId: currentUserId, token: newToken);
        },
      );
    } catch (_) {}
  }

  Future<void> deleteDeviceToken() async {
    final userId = _activeUserId;
    _activeUserId = null;
    await _tokenRefreshSubscription?.cancel();
    _tokenRefreshSubscription = null;

    if (Firebase.apps.isEmpty) {
      return;
    }

    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null || token.isEmpty) {
        return;
      }
      final client = Supabase.instance.client;
      var query = client.from('device_tokens').delete().eq('token', token);
      if (userId != null && userId.isNotEmpty) {
        query = query.eq('user_id', userId);
      }
      await query;
    } catch (_) {}
  }

  Future<void> _upsertToken({
    required String userId,
    required String token,
  }) async {
    try {
      await Supabase.instance.client.from('device_tokens').upsert(
        {
          'user_id': userId,
          'token': token,
          'platform': _platformName(),
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        },
        onConflict: 'token',
      );
    } catch (_) {}
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    final notification = message.notification;
    final title = notification?.title ?? message.data['title']?.toString();
    final body = notification?.body ?? message.data['body']?.toString();

    if ((title == null || title.isEmpty) && (body == null || body.isEmpty)) {
      return;
    }

    final androidDetails = AndroidNotificationDetails(
      _androidChannel.id,
      _androidChannel.name,
      channelDescription: _androidChannel.description,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );
    const darwinDetails = DarwinNotificationDetails();
    final details = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
      macOS: darwinDetails,
    );

    final notificationId = message.hashCode & 0x7fffffff;
    await _localNotifications.show(
      id: notificationId,
      title: title ?? 'Harmoni Market',
      body: body ?? '',
      notificationDetails: details,
      payload: jsonEncode(message.data),
    );
  }

  void _onLocalNotificationTap(NotificationResponse response) {
    final payload = response.payload;
    if (payload == null || payload.isEmpty) {
      _navigateByData(const <String, dynamic>{});
      return;
    }
    try {
      final decoded = jsonDecode(payload);
      if (decoded is Map<String, dynamic>) {
        _navigateByData(decoded);
        return;
      }
    } catch (_) {}
    _navigateByData(const <String, dynamic>{});
  }

  void _handleMessageNavigation(RemoteMessage message) {
    _navigateByData(message.data);
  }

  void _navigateByData(Map<String, dynamic> data) {
    final navigator = _navigatorKey?.currentState;
    if (navigator == null) {
      return;
    }

    final route = data['route']?.toString().toLowerCase() ?? '';
    final type = data['type']?.toString().toLowerCase() ?? '';
    final hasConversation =
        (data['conversation_id']?.toString().isNotEmpty ?? false);

    if (route == '/notifications') {
      navigator.pushNamed('/notifications');
      return;
    }

    if (type == 'chat' ||
        type == 'message' ||
        route == '/chat' ||
        hasConversation) {
      navigator.pushNamedAndRemoveUntil('/main', (_) => false, arguments: 1);
      return;
    }

    navigator.pushNamedAndRemoveUntil('/main', (_) => false, arguments: 0);
  }

  String _platformName() {
    if (kIsWeb) {
      return 'web';
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'android';
      case TargetPlatform.iOS:
        return 'ios';
      case TargetPlatform.macOS:
        return 'macos';
      case TargetPlatform.windows:
        return 'windows';
      case TargetPlatform.linux:
        return 'linux';
      case TargetPlatform.fuchsia:
        return 'fuchsia';
    }
  }

  Future<void> dispose() async {
    await _tokenRefreshSubscription?.cancel();
    await _foregroundSubscription?.cancel();
    await _openedAppSubscription?.cancel();
    _tokenRefreshSubscription = null;
    _foregroundSubscription = null;
    _openedAppSubscription = null;
  }
}
