import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/notification_model.dart';
import '../repositories/notification_repository.dart';

class NotificationProvider extends ChangeNotifier {
  static const String _channelId = 'harmoni_market_messages';
  static const String _channelName = 'Pesan dan Notifikasi';
  static const String _channelDescription =
      'Notifikasi pesan baru dan pembaruan iklan Harmoni Market';

  final NotificationRepository _repository;
  final FlutterLocalNotificationsPlugin _localNotifications;

  List<NotificationModel> _notifications = [];
  final Set<String> _seenRealtimeIds = {};
  bool _isLoading = false;
  bool _isMarkingRead = false;
  String? _errorMessage;
  bool _localNotificationsInitialized = false;
  RealtimeChannel? _notificationsChannel;
  RealtimeChannel? _messagesChannel;
  String? _listeningUserId;
  bool _disposed = false;

  NotificationProvider({
    NotificationRepository? repository,
    FlutterLocalNotificationsPlugin? localNotifications,
  })  : _repository = repository ?? NotificationRepository(),
        _localNotifications =
            localNotifications ?? FlutterLocalNotificationsPlugin();

  List<NotificationModel> get notifications => List.unmodifiable(_notifications);
  int get unreadCount => _notifications.where((item) => item.isUnread).length;
  bool get hasUnread => unreadCount > 0;
  bool get isLoading => _isLoading;
  bool get isMarkingRead => _isMarkingRead;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;
  bool get isEmpty => !_isLoading && !hasError && _notifications.isEmpty;

  String? _resolveUserId(String? userId) {
    if (userId != null && userId.trim().isNotEmpty) {
      return userId.trim();
    }
    try {
      return _repository.currentUserId;
    } catch (_) {
      return null;
    }
  }

  Future<void> initializeLocalNotifications() async {
    if (_localNotificationsInitialized) {
      return;
    }

    try {
      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );
      const darwinSettings = DarwinInitializationSettings();
      const settings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
        macOS: darwinSettings,
      );

      await _localNotifications.initialize(settings: settings);

      await _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();

      _localNotificationsInitialized = true;
    } catch (_) {}
  }

  Future<void> showLocalNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    try {
      await initializeLocalNotifications();
      if (!_localNotificationsInitialized) {
        return;
      }

      const androidDetails = AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.high,
        priority: Priority.high,
      );
      const darwinDetails = DarwinNotificationDetails();
      const details = NotificationDetails(
        android: androidDetails,
        iOS: darwinDetails,
        macOS: darwinDetails,
      );

      final notificationId = DateTime.now().millisecondsSinceEpoch % 2147483647;
      await _localNotifications.show(
        id: notificationId,
        title: title,
        body: body,
        notificationDetails: details,
        payload: payload,
      );
    } catch (_) {}
  }

  Future<void> loadNotifications({
    String? userId,
    bool forceRefresh = false,
  }) async {
    if (_isLoading && !forceRefresh) {
      return;
    }

    final resolvedUserId = _resolveUserId(userId);
    if (resolvedUserId == null) {
      _notifications = [];
      _errorMessage = 'Silakan masuk terlebih dahulu untuk melihat notifikasi.';
      _isLoading = false;
      _notify();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    _notify();

    try {
      _notifications = await _repository.fetchNotifications(resolvedUserId);
      _errorMessage = null;
    } catch (_) {
      _errorMessage =
          'Tidak dapat memuat notifikasi. Periksa koneksi internetmu lalu coba lagi.';
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  void startRealtimeListeners({
    String? userId,
    bool listenMessages = true,
  }) {
    final resolvedUserId = _resolveUserId(userId);
    if (resolvedUserId == null) {
      return;
    }

    if (_listeningUserId == resolvedUserId && _notificationsChannel != null) {
      return;
    }

    stopRealtimeListeners();
    _listeningUserId = resolvedUserId;
    initializeLocalNotifications();

    try {
      _notificationsChannel = _repository.subscribeNotifications(
        userId: resolvedUserId,
        onInsert: (notification) {
          if (_seenRealtimeIds.contains(notification.id)) {
            return;
          }
          _seenRealtimeIds.add(notification.id);
          _notifications = [
            notification,
            ..._notifications.where((item) => item.id != notification.id),
          ];
          _notify();
          showLocalNotification(
            title: notification.title.isEmpty
                ? 'Notifikasi baru'
                : notification.title,
            body: notification.body,
            payload: notification.referenceId,
          );
        },
      );

      if (listenMessages) {
        _messagesChannel = _repository.subscribeIncomingMessages(
          userId: resolvedUserId,
          onInsert: (message) {
            final messageId = (message['id'] ?? '').toString();
            if (messageId.isNotEmpty && _seenRealtimeIds.contains('msg:$messageId')) {
              return;
            }
            if (messageId.isNotEmpty) {
              _seenRealtimeIds.add('msg:$messageId');
            }
            final content = (message['content'] ?? '').toString().trim();
            final conversationId = message['conversation_id']?.toString();
            showLocalNotification(
              title: 'Pesan baru masuk',
              body: content.isEmpty ? 'Kamu menerima pesan baru.' : content,
              payload: conversationId,
            );
          },
        );
      }
    } catch (_) {}
  }

  Future<void> stopRealtimeListeners() async {
    final notifChannel = _notificationsChannel;
    final msgChannel = _messagesChannel;
    _notificationsChannel = null;
    _messagesChannel = null;
    _listeningUserId = null;

    try {
      if (notifChannel != null) {
        await _repository.unsubscribeChannel(notifChannel);
      }
      if (msgChannel != null) {
        await _repository.unsubscribeChannel(msgChannel);
      }
    } catch (_) {}
  }

  Future<bool> markAllAsRead({String? userId}) async {
    final resolvedUserId = _resolveUserId(userId);
    if (resolvedUserId == null || !hasUnread || _isMarkingRead) {
      return false;
    }

    final previous = List<NotificationModel>.from(_notifications);
    _isMarkingRead = true;
    _notifications =
        _notifications.map((item) => item.copyWith(isRead: true)).toList();
    _notify();

    try {
      await _repository.markAllAsRead(resolvedUserId);
      return true;
    } catch (_) {
      _notifications = previous;
      _notify();
      return false;
    } finally {
      _isMarkingRead = false;
      _notify();
    }
  }

  Future<void> markAsRead(String notificationId) async {
    final index =
        _notifications.indexWhere((item) => item.id == notificationId);
    if (index == -1 || _notifications[index].isRead) {
      return;
    }

    final previous = _notifications[index];
    final updated = List<NotificationModel>.from(_notifications);
    updated[index] = previous.copyWith(isRead: true);
    _notifications = updated;
    _notify();

    try {
      await _repository.markAsRead(notificationId);
    } catch (_) {
      final restored = List<NotificationModel>.from(_notifications);
      restored[index] = previous;
      _notifications = restored;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    stopRealtimeListeners();
    super.dispose();
  }
}
