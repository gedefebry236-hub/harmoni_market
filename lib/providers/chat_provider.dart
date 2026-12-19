import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:harmoni_market/models/conversation_model.dart';
import 'package:harmoni_market/models/message_model.dart';
import 'package:harmoni_market/repositories/chat_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ChatProvider extends ChangeNotifier {
  final ChatRepository _repository;

  ChatProvider({ChatRepository? repository})
      : _repository = repository ?? ChatRepository();

  List<ConversationModel> _conversations = [];
  bool _isLoading = false;
  String? _errorMessage;
  RealtimeChannel? _realtimeChannel;

  List<MessageModel> _messages = [];
  bool _isLoadingMessages = false;
  bool _isSendingMessage = false;
  String? _messagesError;
  StreamSubscription<List<MessageModel>>? _messagesSubscription;
  String? _activeConversationId;

  List<ConversationModel> get conversations => List.unmodifiable(_conversations);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<MessageModel> get messages => List.unmodifiable(_messages);
  bool get isLoadingMessages => _isLoadingMessages;
  bool get isSendingMessage => _isSendingMessage;
  String? get messagesError => _messagesError;
  String? get currentUserId => _repository.currentUserId;

  int get totalUnreadCount =>
      _conversations.fold(0, (sum, item) => sum + item.unreadCount);

  Future<void> fetchConversations({bool showLoading = true}) async {
    if (showLoading) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final result = await _repository.getConversations();
      result.sort((a, b) => b.sortTimestamp.compareTo(a.sortTimestamp));
      _conversations = result;
      _errorMessage = null;
    } catch (_) {
      _errorMessage =
          'Gagal memuat daftar percakapan. Periksa koneksi internet Anda.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void openChatRoom(String conversationId) {
    _messagesSubscription?.cancel();
    _activeConversationId = conversationId;
    _isLoadingMessages = true;
    _messagesError = null;
    _messages = [];
    notifyListeners();

    markAsRead(conversationId);

    _messagesSubscription =
        _repository.streamMessages(conversationId).listen(
      (data) {
        if (_activeConversationId != conversationId) return;
        _messages = data;
        _isLoadingMessages = false;
        _messagesError = null;
        notifyListeners();

        final uid = currentUserId;
        final hasUnreadFromOpponent = uid != null &&
            data.any((msg) => msg.senderId != uid && !msg.isRead);
        if (hasUnreadFromOpponent) {
          markAsRead(conversationId);
        }
      },
      onError: (_) {
        if (_activeConversationId != conversationId) return;
        _isLoadingMessages = false;
        _messagesError =
            'Gagal memuat pesan. Periksa koneksi internet Anda.';
        notifyListeners();
      },
    );
  }

  void closeChatRoom() {
    _messagesSubscription?.cancel();
    _messagesSubscription = null;
    _activeConversationId = null;
  }

  Future<bool> sendMessage(String conversationId, String content) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty || _isSendingMessage) return false;

    _isSendingMessage = true;
    notifyListeners();

    try {
      final sent = await _repository.sendMessage(
        conversationId: conversationId,
        content: trimmed,
      );

      final index = _conversations.indexWhere((c) => c.id == conversationId);
      if (index != -1) {
        final updated = List<ConversationModel>.from(_conversations);
        updated[index] = updated[index].copyWith(
          lastMessage: sent.content,
          lastMessageAt: sent.createdAt,
        );
        updated.sort((a, b) => b.sortTimestamp.compareTo(a.sortTimestamp));
        _conversations = updated;
      }

      return true;
    } catch (_) {
      return false;
    } finally {
      _isSendingMessage = false;
      notifyListeners();
    }
  }

  Future<void> markAsRead(String conversationId) async {
    final index = _conversations.indexWhere((c) => c.id == conversationId);
    if (index != -1 && _conversations[index].unreadCount > 0) {
      final updated = List<ConversationModel>.from(_conversations);
      updated[index] = updated[index].copyWith(unreadCount: 0);
      _conversations = updated;
      notifyListeners();
    }

    try {
      await _repository.markConversationAsRead(conversationId);
    } catch (_) {
      // Abaikan kegagalan sinkronisasi agar UI tetap responsif saat ruang chat dibuka.
    }
  }

  void startRealtimeListener() {
    if (_realtimeChannel != null) return;
    _realtimeChannel = _repository.subscribeToConversationUpdates(() {
      fetchConversations(showLoading: false);
    });
  }

  void stopRealtimeListener() {
    final channel = _realtimeChannel;
    if (channel == null) return;
    _realtimeChannel = null;
    _repository.unsubscribe(channel);
  }

  Future<ConversationModel?> getOrCreateConversation({
    required String listingId,
    required String sellerId,
  }) async {
    final conversation = await _repository.getOrCreateConversation(
      listingId: listingId,
      sellerId: sellerId,
    );
    final existingIndex =
        _conversations.indexWhere((c) => c.id == conversation.id);
    if (existingIndex == -1) {
      _conversations = [conversation, ..._conversations];
      notifyListeners();
    }
    return conversation;
  }

  Future<ConversationModel?> getConversationById(String conversationId) {
    return _repository.getConversationById(conversationId);
  }

  @override
  void dispose() {
    closeChatRoom();
    stopRealtimeListener();
    super.dispose();
  }
}
