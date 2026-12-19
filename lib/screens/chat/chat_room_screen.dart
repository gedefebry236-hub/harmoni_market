import 'package:flutter/material.dart';
import 'package:harmoni_market/models/conversation_model.dart';
import 'package:harmoni_market/models/message_model.dart';
import 'package:harmoni_market/providers/chat_provider.dart';
import 'package:provider/provider.dart';

class ChatRoomScreen extends StatefulWidget {
  final ConversationModel conversation;

  const ChatRoomScreen({
    super.key,
    required this.conversation,
  });

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  static const Color _primaryTeal = Color(0xFF0E6B64);
  static const Color _lightTeal = Color(0xFFE6F4F1);
  static const Color _accentOrange = Color(0xFFF97316);
  static const Color _backgroundGray = Color(0xFFF8FAFB);
  static const Color _surfaceWhite = Color(0xFFFFFFFF);
  static const Color _borderGray = Color(0xFFE5E7EB);
  static const Color _textPrimary = Color(0xFF111827);
  static const Color _textSecondary = Color(0xFF6B7280);
  static const Color _errorRed = Color(0xFFDC2626);

  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final ChatProvider _chatProvider;
  int _lastMessageCount = 0;

  @override
  void initState() {
    super.initState();
    _chatProvider = context.read<ChatProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _chatProvider.openChatRoom(widget.conversation.id);
    });
  }

  @override
  void dispose() {
    _chatProvider.closeChatRoom();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _sendText(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final success =
        await _chatProvider.sendMessage(widget.conversation.id, trimmed);
    if (!mounted) return;

    if (success) {
      _scrollToBottom();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal mengirim pesan. Coba lagi.'),
          backgroundColor: _errorRed,
        ),
      );
    }
  }

  Future<void> _handleSendInput() async {
    final text = _messageController.text;
    if (text.trim().isEmpty) return;
    _messageController.clear();
    await _sendText(text);
  }

  Future<void> _handleQuickCod() async {
    final itemName = widget.conversation.listingTitle?.trim().isNotEmpty == true
        ? widget.conversation.listingTitle!
        : 'barang ini';
    await _sendText(
      'Halo, apakah bisa COD untuk $itemName? Lokasi & jam berapa yang cocok?',
    );
  }

  @override
  Widget build(BuildContext context) {
    final listingTitle = widget.conversation.listingTitle?.trim();
    final hasListingBanner = listingTitle != null && listingTitle.isNotEmpty;

    return Scaffold(
      backgroundColor: _backgroundGray,
      appBar: AppBar(
        backgroundColor: _surfaceWhite,
        foregroundColor: _textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: _borderGray),
        ),
        title: Row(
          children: [
            _buildAvatar(),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                widget.conversation.opponentName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          if (hasListingBanner) _buildListingBanner(listingTitle),
          Expanded(
            child: Consumer<ChatProvider>(
              builder: (context, provider, _) {
                if (provider.isLoadingMessages) {
                  return const Center(
                    child: CircularProgressIndicator(color: _primaryTeal),
                  );
                }

                if (provider.messagesError != null) {
                  return _buildErrorState(
                    message: provider.messagesError!,
                    onRetry: () =>
                        provider.openChatRoom(widget.conversation.id),
                  );
                }

                if (provider.messages.isEmpty) {
                  return _buildEmptyState();
                }

                if (provider.messages.length != _lastMessageCount) {
                  _lastMessageCount = provider.messages.length;
                  _scrollToBottom();
                }

                final currentUserId = provider.currentUserId;

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  itemCount: provider.messages.length,
                  itemBuilder: (context, index) {
                    final message = provider.messages[index];
                    final previous =
                        index > 0 ? provider.messages[index - 1] : null;
                    final showDateHeader = previous == null ||
                        !_isSameDay(previous.createdAt, message.createdAt);
                    final isMe =
                        currentUserId != null && message.senderId == currentUserId;

                    return Column(
                      children: [
                        if (showDateHeader)
                          _DateSeparator(
                            label: _formatDateLabel(message.createdAt),
                          ),
                        _MessageBubble(
                          message: message,
                          isMe: isMe,
                          formattedTime: _formatTime(message.createdAt),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    final avatarUrl = widget.conversation.opponentAvatarUrl;
    if (avatarUrl != null && avatarUrl.trim().isNotEmpty) {
      return CircleAvatar(
        radius: 19,
        backgroundColor: _lightTeal,
        backgroundImage: NetworkImage(avatarUrl),
      );
    }

    return CircleAvatar(
      radius: 19,
      backgroundColor: _lightTeal,
      child: Text(
        widget.conversation.opponentInitial,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: _primaryTeal,
        ),
      ),
    );
  }

  Widget _buildListingBanner(String listingTitle) {
    final price = widget.conversation.listingPrice;
    final bannerText = price != null
        ? '$listingTitle - ${_formatRupiah(price)}'
        : listingTitle;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: _surfaceWhite,
        border: Border(
          bottom: BorderSide(color: _borderGray, width: 1),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: _lightTeal,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.shopping_bag_outlined,
              size: 16,
              color: _primaryTeal,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              bannerText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: _textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      decoration: const BoxDecoration(
        color: _surfaceWhite,
        border: Border(
          top: BorderSide(color: _borderGray, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Consumer<ChatProvider>(
            builder: (context, provider, _) {
              final isSending = provider.isSendingMessage;
              return Row(
                children: [
                  OutlinedButton(
                    onPressed: isSending ? null : _handleQuickCod,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _primaryTeal,
                      side: const BorderSide(color: _accentOrange, width: 1.3),
                      shape: const CircleBorder(),
                      padding: const EdgeInsets.all(12),
                      minimumSize: const Size(44, 44),
                    ),
                    child: const Text(
                      'COD',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: _accentOrange,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _handleSendInput(),
                      minLines: 1,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: 'Tulis pesan...',
                        hintStyle: const TextStyle(
                          fontSize: 14,
                          color: _textSecondary,
                        ),
                        filled: true,
                        fillColor: _surfaceWhite,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(color: _borderGray),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(
                            color: _primaryTeal,
                            width: 1.4,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: isSending ? null : _handleSendInput,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryTeal,
                      foregroundColor: _surfaceWhite,
                      minimumSize: const Size(0, 44),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    child: isSending
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: _surfaceWhite,
                            ),
                          )
                        : const Text(
                            'Kirim',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: const BoxDecoration(
                color: _lightTeal,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.chat_outlined,
                size: 28,
                color: _primaryTeal,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Belum ada pesan',
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w600,
                color: _textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Mulai negosiasi atau tekan tombol COD untuk mengirim ajakan bertemu.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: _textSecondary,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState({
    required String message,
    required VoidCallback onRetry,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: const BoxDecoration(
                color: Color(0xFFFEE2E2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.wifi_off_rounded,
                size: 28,
                color: _errorRed,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13.5,
                color: _textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryTeal,
                foregroundColor: _surfaceWhite,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _formatDateLabel(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(dateTime.year, dateTime.month, dateTime.day);
    final diff = today.difference(target).inDays;

    if (diff == 0) return 'Hari ini';
    if (diff == 1) return 'Kemarin';

    final day = dateTime.day.toString().padLeft(2, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    return '$day/$month/${dateTime.year}';
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _formatRupiah(int amount) {
    final digits = amount.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(digits[i]);
    }
    return 'Rp $buffer';
  }
}

class _DateSeparator extends StatelessWidget {
  final String label;

  const _DateSeparator({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14, top: 4),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: const Color(0xFFE5E7EB),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xFF4B5563),
            ),
          ),
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isMe;
  final String formattedTime;

  const _MessageBubble({
    required this.message,
    required this.isMe,
    required this.formattedTime,
  });

  static const Color _primaryTeal = Color(0xFF0E6B64);
  static const Color _borderGray = Color(0xFFE5E7EB);
  static const Color _textPrimary = Color(0xFF111827);
  static const Color _textSecondary = Color(0xFF6B7280);

  @override
  Widget build(BuildContext context) {
    final maxWidth = MediaQuery.of(context).size.width * 0.74;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment:
            isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Align(
            alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isMe ? _primaryTeal : Colors.white,
                  border: isMe
                      ? null
                      : Border.all(color: _borderGray, width: 1),
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(16),
                    topRight: const Radius.circular(16),
                    bottomLeft: Radius.circular(isMe ? 16 : 4),
                    bottomRight: Radius.circular(isMe ? 4 : 16),
                  ),
                ),
                child: Text(
                  message.content,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.38,
                    color: isMe ? Colors.white : _textPrimary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Text(
              isMe
                  ? '$formattedTime · ${message.isRead ? 'Terbaca' : 'Terkirim'}'
                  : formattedTime,
              style: const TextStyle(
                fontSize: 11.5,
                color: _textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
