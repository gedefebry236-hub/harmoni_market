import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/notification_model.dart';

class NotificationRepository {
  final SupabaseClient? _injectedClient;

  NotificationRepository({SupabaseClient? client}) : _injectedClient = client;

  SupabaseClient get _client => _injectedClient ?? Supabase.instance.client;

  String? get currentUserId => _client.auth.currentUser?.id;

  Future<List<NotificationModel>> fetchNotifications(String userId) async {
    final response = await _client
        .from('notifications')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (response as List<dynamic>)
        .map(
          (row) => NotificationModel.fromJson(
            Map<String, dynamic>.from(row as Map),
          ),
        )
        .toList();
  }

  Future<void> markAllAsRead(String userId) async {
    await _client
        .from('notifications')
        .update({'is_read': true})
        .eq('user_id', userId)
        .eq('is_read', false);
  }

  Future<void> markAsRead(String notificationId) async {
    await _client
        .from('notifications')
        .update({'is_read': true})
        .eq('id', notificationId);
  }

  RealtimeChannel subscribeNotifications({
    required String userId,
    required void Function(NotificationModel notification) onInsert,
  }) {
    return _client
        .channel('public:notifications:$userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'notifications',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
          callback: (payload) {
            final record = payload.newRecord;
            if (record.isEmpty) {
              return;
            }
            onInsert(
              NotificationModel.fromJson(Map<String, dynamic>.from(record)),
            );
          },
        )
        .subscribe();
  }

  RealtimeChannel subscribeIncomingMessages({
    required String userId,
    required void Function(Map<String, dynamic> message) onInsert,
  }) {
    return _client
        .channel('public:messages:$userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          callback: (payload) {
            final record = payload.newRecord;
            if (record.isEmpty) {
              return;
            }
            final senderId = (record['sender_id'] ?? '').toString();
            if (senderId == userId) {
              return;
            }
            onInsert(Map<String, dynamic>.from(record));
          },
        )
        .subscribe();
  }

  Future<void> unsubscribeChannel(RealtimeChannel channel) async {
    await _client.removeChannel(channel);
  }
}
