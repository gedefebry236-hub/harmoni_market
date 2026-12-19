import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/notification_model.dart';
import '../../providers/notification_provider.dart';

class NotificationsScreen extends StatefulWidget {
  final String? userId;
  final ValueChanged<NotificationModel>? onNotificationTap;

  const NotificationsScreen({
    super.key,
    this.userId,
    this.onNotificationTap,
  });

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  static const Color _primaryTeal = Color(0xFF0E6B64);
  static const Color _unreadBg = Color(0xFFE6F4F1);
  static const Color _warningBg = Color(0xFFFEF3C7);
  static const Color _warningText = Color(0xFF92400E);
  static const Color _neutralAvatarBg = Color(0xFFEAECEF);
  static const Color _borderColor = Color(0xFFE5E7EB);
  static const Color _textPrimary = Color(0xFF111827);
  static const Color _textSecondary = Color(0xFF6B7280);

  static const List<String> _weekdays = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static const List<String> _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final provider = context.read<NotificationProvider>();
      provider.loadNotifications(userId: widget.userId);
      provider.startRealtimeListeners(userId: widget.userId);
    });
  }

  String _formatTimestamp(DateTime dateTime) {
    final now = DateTime.now();
    final local = dateTime.toLocal();
    final diff = now.difference(local);

    if (diff.inMinutes < 1) {
      return 'Baru saja';
    }
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes} menit lalu';
    }
    if (diff.inHours < 24 && now.day == local.day && now.month == local.month) {
      return '${diff.inHours} jam lalu';
    }
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    if (local.year == yesterday.year &&
        local.month == yesterday.month &&
        local.day == yesterday.day) {
      return 'Kemarin';
    }
    if (diff.inDays < 7) {
      return _weekdays[local.weekday - 1];
    }
    return '${local.day} ${_shortMonths[local.month - 1]}';
  }

  Future<void> _handleMarkAllRead(NotificationProvider provider) async {
    final success = await provider.markAllAsRead(userId: widget.userId);
    if (!mounted) {
      return;
    }
    if (!success && provider.hasUnread) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Gagal menandai notifikasi sebagai dibaca.'),
          ),
        );
    }
  }

  void _handleTap(NotificationProvider provider, NotificationModel item) {
    if (item.isUnread) {
      provider.markAsRead(item.id);
    }
    widget.onNotificationTap?.call(item);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationProvider>();
    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(provider, canPop),
            const Divider(height: 1, thickness: 1, color: _borderColor),
            Expanded(
              child: RefreshIndicator(
                color: _primaryTeal,
                onRefresh: () => provider.loadNotifications(
                  userId: widget.userId,
                  forceRefresh: true,
                ),
                child: _buildBody(provider),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(NotificationProvider provider, bool canPop) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(canPop ? 6 : 20, 14, 12, 14),
      child: Row(
        children: [
          if (canPop)
            IconButton(
              onPressed: () => Navigator.of(context).maybePop(),
              tooltip: 'Kembali',
              icon: const Icon(Icons.arrow_back_rounded, color: _textPrimary),
            ),
          const Expanded(
            child: Text(
              'Notifikasi',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: _textPrimary,
                letterSpacing: -0.3,
              ),
            ),
          ),
          TextButton(
            onPressed: provider.hasUnread && !provider.isMarkingRead
                ? () => _handleMarkAllRead(provider)
                : null,
            style: TextButton.styleFrom(
              foregroundColor: _primaryTeal,
              disabledForegroundColor: _textSecondary.withValues(alpha: 0.6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            ),
            child: const Text(
              'Tandai dibaca',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(NotificationProvider provider) {
    if (provider.isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: _primaryTeal),
            SizedBox(height: 12),
            Text(
              'Memuat notifikasi...',
              style: TextStyle(fontSize: 14, color: _textSecondary),
            ),
          ],
        ),
      );
    }

    if (provider.hasError) {
      return _ScrollableStatus(
        icon: Icons.cloud_off_rounded,
        iconColor: const Color(0xFFDC2626),
        iconBg: const Color(0xFFFEE2E2),
        title: 'Gagal memuat notifikasi',
        message: provider.errorMessage ?? 'Terjadi kesalahan koneksi.',
        actionLabel: 'Coba lagi',
        onAction: () => provider.loadNotifications(
          userId: widget.userId,
          forceRefresh: true,
        ),
      );
    }

    if (provider.isEmpty) {
      return const _ScrollableStatus(
        icon: Icons.notifications_none_rounded,
        iconColor: _primaryTeal,
        iconBg: _unreadBg,
        title: 'Belum ada notifikasi',
        message: 'Pesan baru dan info iklanmu akan muncul di sini.',
      );
    }

    final items = provider.notifications;
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: items.length,
      separatorBuilder: (_, _) => const Divider(
        height: 1,
        thickness: 1,
        color: _borderColor,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        return _NotificationTile(
          notification: item,
          timeLabel: _formatTimestamp(item.createdAt),
          onTap: () => _handleTap(provider, item),
        );
      },
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final NotificationModel notification;
  final String timeLabel;
  final VoidCallback onTap;

  const _NotificationTile({
    required this.notification,
    required this.timeLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isUnread = notification.isUnread;
    final isStatus = notification.isListingStatus;

    final Color avatarBg;
    final Color avatarText;
    if (isStatus) {
      avatarBg = _NotificationsScreenState._warningBg;
      avatarText = _NotificationsScreenState._warningText;
    } else if (isUnread) {
      avatarBg = _NotificationsScreenState._primaryTeal;
      avatarText = Colors.white;
    } else {
      avatarBg = _NotificationsScreenState._neutralAvatarBg;
      avatarText = _NotificationsScreenState._textPrimary;
    }

    return Material(
      color: isUnread ? _NotificationsScreenState._unreadBg : Colors.white,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: avatarBg,
                child: Text(
                  notification.initial,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: avatarText,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification.title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight:
                            isUnread ? FontWeight.w700 : FontWeight.w600,
                        color: _NotificationsScreenState._textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      notification.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: Color(0xFF4B5563),
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      timeLabel,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: _NotificationsScreenState._textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScrollableStatus extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _ScrollableStatus({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: iconBg,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: 32, color: iconColor),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: _NotificationsScreenState._textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        color: _NotificationsScreenState._textSecondary,
                        height: 1.4,
                      ),
                    ),
                    if (actionLabel != null && onAction != null) ...[
                      const SizedBox(height: 18),
                      ElevatedButton(
                        onPressed: onAction,
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              _NotificationsScreenState._primaryTeal,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          actionLabel!,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
