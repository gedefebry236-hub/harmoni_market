import 'package:flutter/material.dart';
import 'package:harmoni_market/models/conversation_model.dart';
import 'package:harmoni_market/providers/chat_provider.dart';
import 'package:harmoni_market/screens/chat/chat_room_screen.dart';
import 'package:provider/provider.dart';

class ChatListScreen extends StatefulWidget {
  final void Function(ConversationModel conversation)? onConversationTap;

  const ChatListScreen({
    super.key,
    this.onConversationTap,
  });

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  static const Color _primaryTeal = Color(0xFF0E6B64);
  static const Color _surfaceWhite = Color(0xFFFFFFFF);
  static const Color _borderGray = Color(0xFFE5E7EB);
  static const Color _textPrimary = Color(0xFF111827);
  static const Color _textSecondary = Color(0xFF6B7280);
  static const Color _errorRed = Color(0xFFDC2626);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<ChatProvider>();
      provider.fetchConversations();
      provider.startRealtimeListener();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _surfaceWhite,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Text(
                'Chat',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: _textPrimary,
                ),
              ),
            ),
            const Divider(height: 1, thickness: 1, color: _borderGray),
            Expanded(
              child: Consumer<ChatProvider>(
                builder: (context, provider, _) {
                  if (provider.isLoading) {
                    return const Center(
                      child: CircularProgressIndicator(color: _primaryTeal),
                    );
                  }

                  if (provider.errorMessage != null) {
                    return _buildErrorState(
                      message: provider.errorMessage!,
                      onRetry: () => provider.fetchConversations(),
                    );
                  }

                  if (provider.conversations.isEmpty) {
                    return _buildEmptyState();
                  }

                  return RefreshIndicator(
                    color: _primaryTeal,
                    onRefresh: () =>
                        provider.fetchConversations(showLoading: false),
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: provider.conversations.length,
                      separatorBuilder: (_, __) => const Divider(
                        height: 1,
                        thickness: 1,
                        color: _borderGray,
                      ),
                      itemBuilder: (context, index) {
                        final conversation = provider.conversations[index];
                        return _ConversationTile(
                          conversation: conversation,
                          formattedTime:
                              _formatTimestamp(conversation.sortTimestamp),
                          onTap: () => _handleConversationTap(
                            context,
                            provider,
                            conversation,
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleConversationTap(
    BuildContext context,
    ChatProvider provider,
    ConversationModel conversation,
  ) {
    provider.markAsRead(conversation.id);
    if (widget.onConversationTap != null) {
      widget.onConversationTap!(conversation);
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChatRoomScreen(conversation: conversation),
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
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: Color(0xFFE6F4F1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.chat_bubble_outline_rounded,
                size: 32,
                color: _primaryTeal,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Belum ada percakapan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Mulai chat dengan penjual dari halaman detail barang untuk menegosiasikan harga atau titik COD.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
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
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: Color(0xFFFEE2E2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.wifi_off_rounded,
                size: 32,
                color: _errorRed,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Gagal memuat chat',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13.5,
                color: _textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryTeal,
                foregroundColor: _surfaceWhite,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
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

  String _formatTimestamp(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final targetDate = DateTime(dateTime.year, dateTime.month, dateTime.day);
    final differenceDays = today.difference(targetDate).inDays;

    if (differenceDays == 0) {
      final hour = dateTime.hour.toString().padLeft(2, '0');
      final minute = dateTime.minute.toString().padLeft(2, '0');
      return '$hour:$minute';
    }

    if (differenceDays == 1) {
      return 'Kemarin';
    }

    if (differenceDays > 1 && differenceDays < 7) {
      const days = [
        'Senin',
        'Selasa',
        'Rabu',
        'Kamis',
        'Jumat',
        'Sabtu',
        'Minggu',
      ];
      return days[dateTime.weekday - 1];
    }

    final day = dateTime.day.toString().padLeft(2, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    final year = (dateTime.year % 100).toString().padLeft(2, '0');
    return '$day/$month/$year';
  }
}

class _ConversationTile extends StatelessWidget {
  final ConversationModel conversation;
  final String formattedTime;
  final VoidCallback onTap;

  const _ConversationTile({
    required this.conversation,
    required this.formattedTime,
    required this.onTap,
  });

  static const Color _accentOrange = Color(0xFFF97316);
  static const Color _textPrimary = Color(0xFF111827);
  static const Color _textSecondary = Color(0xFF6B7280);

  static const List<_AvatarStyle> _avatarPalette = [
    _AvatarStyle(background: Color(0xFFE6F4F1), foreground: Color(0xFF0E6B64)),
    _AvatarStyle(background: Color(0xFFFEF3C7), foreground: Color(0xFF92400E)),
    _AvatarStyle(background: Color(0xFFDBEAFE), foreground: Color(0xFF1D4ED8)),
    _AvatarStyle(background: Color(0xFFEDE9FE), foreground: Color(0xFF6D28D9)),
  ];

  @override
  Widget build(BuildContext context) {
    final avatarStyle = _resolveAvatarStyle(conversation.opponentName);
    final previewText = (conversation.lastMessage ?? '').trim().isNotEmpty
        ? conversation.lastMessage!
        : 'Belum ada pesan';

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: avatarStyle.background,
              child: Text(
                conversation.opponentInitial,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: avatarStyle.foreground,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    conversation.opponentName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: _textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    previewText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: _textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  formattedTime,
                  style: const TextStyle(
                    fontSize: 12,
                    color: _textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                if (conversation.unreadCount > 0)
                  Container(
                    constraints: const BoxConstraints(minWidth: 22),
                    height: 22,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: _accentOrange,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      conversation.unreadCount > 99
                          ? '99+'
                          : '${conversation.unreadCount}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  )
                else
                  const SizedBox(height: 22),
              ],
            ),
          ],
        ),
      ),
    );
  }

  _AvatarStyle _resolveAvatarStyle(String name) {
    if (name.isEmpty) return _avatarPalette[0];
    final hash = name.codeUnits.fold<int>(0, (prev, code) => prev + code);
    return _avatarPalette[hash % _avatarPalette.length];
  }
}

class _AvatarStyle {
  final Color background;
  final Color foreground;

  const _AvatarStyle({
    required this.background,
    required this.foreground,
  });
}
