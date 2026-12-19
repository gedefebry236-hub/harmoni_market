import 'package:flutter/foundation.dart';
import 'package:harmoni_market/models/conversation_model.dart';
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

  List<ConversationModel> get conversations => List.unmodifiable(_conversations);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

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

  @override
  void dispose() {
    stopRealtimeListener();
    super.dispose();
  }
}
