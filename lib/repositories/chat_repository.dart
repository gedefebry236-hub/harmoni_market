import 'package:harmoni_market/models/conversation_model.dart';
import 'package:harmoni_market/models/message_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ChatRepository {
  final SupabaseClient _client;

  ChatRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  String? get currentUserId => _client.auth.currentUser?.id;

  Future<List<ConversationModel>> getConversations() async {
    final userId = currentUserId;
    if (userId == null) {
      throw Exception('Sesi login tidak ditemukan.');
    }

    final response = await _client
        .from('conversations')
        .select('''
          id,
          listing_id,
          buyer_id,
          seller_id,
          last_message,
          last_message_at,
          created_at,
          buyer:profiles!conversations_buyer_id_fkey(id, full_name, avatar_url),
          seller:profiles!conversations_seller_id_fkey(id, full_name, avatar_url),
          listing:listings(id, title, price)
        ''')
        .or('buyer_id.eq.$userId,seller_id.eq.$userId')
        .order('last_message_at', ascending: false, nullsFirst: false)
        .order('created_at', ascending: false);

    final rows = List<Map<String, dynamic>>.from(response);
    if (rows.isEmpty) {
      return [];
    }

    final conversationIds = rows
        .map((row) => row['id'] as String)
        .where((id) => id.isNotEmpty)
        .toList();
    final unreadByConversation = await _fetchUnreadCounts(
      conversationIds: conversationIds,
      currentUserId: userId,
    );

    final conversations = rows
        .map(
          (row) => ConversationModel.fromJson(
            row,
            currentUserId: userId,
            unreadCountOverride: unreadByConversation[row['id'] as String] ?? 0,
          ),
        )
        .toList();

    conversations.sort(
      (a, b) => b.sortTimestamp.compareTo(a.sortTimestamp),
    );
    return conversations;
  }

  Future<Map<String, int>> _fetchUnreadCounts({
    required List<String> conversationIds,
    required String currentUserId,
  }) async {
    if (conversationIds.isEmpty) return {};

    final unreadRows = await _client
        .from('messages')
        .select('conversation_id')
        .inFilter('conversation_id', conversationIds)
        .neq('sender_id', currentUserId)
        .eq('is_read', false);

    final counts = <String, int>{};
    for (final row in List<Map<String, dynamic>>.from(unreadRows)) {
      final conversationId = row['conversation_id'] as String?;
      if (conversationId == null) continue;
      counts[conversationId] = (counts[conversationId] ?? 0) + 1;
    }
    return counts;
  }

  Stream<List<MessageModel>> streamMessages(String conversationId) {
    return _client
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('conversation_id', conversationId)
        .order('created_at', ascending: true)
        .map((rows) => rows.map(MessageModel.fromJson).toList());
  }

  Future<MessageModel> sendMessage({
    required String conversationId,
    required String content,
  }) async {
    final userId = currentUserId;
    if (userId == null) {
      throw Exception('Sesi login tidak ditemukan.');
    }

    final inserted = await _client
        .from('messages')
        .insert({
          'conversation_id': conversationId,
          'sender_id': userId,
          'content': content,
          'is_read': false,
        })
        .select()
        .single();

    final message = MessageModel.fromJson(inserted);

    await _client.from('conversations').update({
      'last_message': content,
      'last_message_at': message.createdAt.toUtc().toIso8601String(),
    }).eq('id', conversationId);

    return message;
  }

  Future<void> markConversationAsRead(String conversationId) async {
    final userId = currentUserId;
    if (userId == null) return;

    await _client
        .from('messages')
        .update({'is_read': true})
        .eq('conversation_id', conversationId)
        .neq('sender_id', userId)
        .eq('is_read', false);
  }

  RealtimeChannel subscribeToConversationUpdates(void Function() onChanged) {
    final channel = _client.channel('chat_list_updates');

    channel
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'conversations',
          callback: (_) => onChanged(),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'messages',
          callback: (_) => onChanged(),
        )
        .subscribe();

    return channel;
  }

  Future<void> unsubscribe(RealtimeChannel channel) async {
    await _client.removeChannel(channel);
  }

  Future<ConversationModel> getOrCreateConversation({
    required String listingId,
    required String sellerId,
  }) async {
    final userId = currentUserId;
    if (userId == null) {
      throw Exception('Sesi login tidak ditemukan.');
    }

    const selectQuery = '''
      id,
      listing_id,
      buyer_id,
      seller_id,
      last_message,
      last_message_at,
      created_at,
      buyer:profiles!conversations_buyer_id_fkey(id, full_name, avatar_url),
      seller:profiles!conversations_seller_id_fkey(id, full_name, avatar_url),
      listing:listings(id, title, price)
    ''';

    final existing = await _client
        .from('conversations')
        .select(selectQuery)
        .eq('listing_id', listingId)
        .eq('buyer_id', userId)
        .eq('seller_id', sellerId)
        .maybeSingle();

    if (existing != null) {
      return ConversationModel.fromJson(
        Map<String, dynamic>.from(existing),
        currentUserId: userId,
      );
    }

    final created = await _client
        .from('conversations')
        .insert({
          'listing_id': listingId,
          'buyer_id': userId,
          'seller_id': sellerId,
        })
        .select(selectQuery)
        .single();

    return ConversationModel.fromJson(
      Map<String, dynamic>.from(created),
      currentUserId: userId,
    );
  }

  Future<ConversationModel?> getConversationById(String conversationId) async {
    final userId = currentUserId;
    if (userId == null) {
      return null;
    }

    final row = await _client
        .from('conversations')
        .select('''
          id,
          listing_id,
          buyer_id,
          seller_id,
          last_message,
          last_message_at,
          created_at,
          buyer:profiles!conversations_buyer_id_fkey(id, full_name, avatar_url),
          seller:profiles!conversations_seller_id_fkey(id, full_name, avatar_url),
          listing:listings(id, title, price)
        ''')
        .eq('id', conversationId)
        .maybeSingle();

    if (row == null) {
      return null;
    }

    return ConversationModel.fromJson(
      Map<String, dynamic>.from(row),
      currentUserId: userId,
    );
  }
}
