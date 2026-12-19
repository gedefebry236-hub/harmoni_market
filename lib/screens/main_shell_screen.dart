import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../models/notification_model.dart';
import '../providers/auth_provider.dart';
import '../providers/chat_provider.dart';
import '../providers/draft_provider.dart';
import '../providers/favorite_provider.dart';
import '../providers/listing_provider.dart';
import '../providers/notification_provider.dart';
import '../providers/profile_provider.dart';
import '../services/notification_service.dart';
import 'chat/chat_list_screen.dart';
import 'chat/chat_room_screen.dart';
import 'chat/notifications_screen.dart';
import 'favorite/favorites_screen.dart';
import 'home/home_screen.dart';
import 'home/listing_detail_screen.dart';
import 'profile/profile_screen.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({
    super.key,
    this.initialIndex = 0,
    this.homeTab,
    this.chatTab,
    this.favoritesTab,
    this.profileTab,
    this.onPostListing,
  });

  final int initialIndex;
  final Widget? homeTab;
  final Widget? chatTab;
  final Widget? favoritesTab;
  final Widget? profileTab;
  final VoidCallback? onPostListing;

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, 3);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _initializeAppProviders();
    });
  }

  T? _maybeRead<T>() {
    try {
      return Provider.of<T>(context, listen: false);
    } catch (_) {
      return null;
    }
  }

  T? _maybeWatch<T>() {
    try {
      return Provider.of<T>(context);
    } catch (_) {
      return null;
    }
  }

  void _initializeAppProviders() {
    final profileProvider = _maybeRead<ProfileProvider>();
    final listingProvider = _maybeRead<ListingProvider>();
    final favoriteProvider = _maybeRead<FavoriteProvider>();
    final notificationProvider = _maybeRead<NotificationProvider>();
    final chatProvider = _maybeRead<ChatProvider>();
    final draftProvider = _maybeRead<DraftProvider>();

    profileProvider?.fetchProfile();
    listingProvider?.fetchMyListings();
    favoriteProvider?.loadFavorites();
    if (notificationProvider != null) {
      notificationProvider.loadNotifications();
      notificationProvider.startRealtimeListeners();
    }
    if (chatProvider != null) {
      chatProvider.fetchConversations();
      chatProvider.startRealtimeListener();
    }
    if (draftProvider != null) {
      if (listingProvider != null) {
        draftProvider.setSyncHandler(listingProvider.submitDraft);
      }
      draftProvider.initialize();
    }
    NotificationService.instance.handlePendingNavigation();
  }

  void _selectTab(int index) {
    if (_currentIndex == index) {
      return;
    }
    setState(() {
      _currentIndex = index;
    });
  }

  void _openPostListing() {
    if (widget.onPostListing != null) {
      widget.onPostListing!();
      return;
    }
    Navigator.of(context).pushNamed('/listing-form');
  }

  void _openNotifications() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NotificationsScreen(
          onNotificationTap: _handleNotificationTap,
        ),
      ),
    );
  }

  Future<void> _handleNotificationTap(NotificationModel notification) async {
    final refId = notification.referenceId;
    if (refId == null || refId.isEmpty) {
      return;
    }

    if (notification.isListingStatus) {
      final listingProvider = _maybeRead<ListingProvider>();
      if (listingProvider == null) return;
      final listing = await listingProvider.fetchListingById(refId);
      if (!mounted || listing == null) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ListingDetailScreen(listing: listing),
        ),
      );
      return;
    }

    final chatProvider = _maybeRead<ChatProvider>();
    if (chatProvider == null) return;
    final conversation = await chatProvider.getConversationById(refId);
    if (!mounted) return;
    if (conversation != null) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ChatRoomScreen(conversation: conversation),
        ),
      );
    } else {
      Navigator.of(context).pop();
      _selectTab(1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = _maybeWatch<AuthProvider>();
    final profileProvider = _maybeWatch<ProfileProvider>();
    final listingProvider = _maybeWatch<ListingProvider>();
    final favoriteProvider = _maybeWatch<FavoriteProvider>();
    final notificationProvider = _maybeWatch<NotificationProvider>();
    final chatProvider = _maybeWatch<ChatProvider>();
    final draftProvider = _maybeWatch<DraftProvider>();

    final userName = profileProvider?.profile?.fullName ??
        authProvider?.user?.userMetadata?['full_name']?.toString() ??
        'Mahasiswa';

    final pages = <Widget>[
      widget.homeTab ??
          (listingProvider != null
              ? HomeScreen(
                  userName: userName,
                  unreadNotifications: notificationProvider?.unreadCount ?? 0,
                  onNotificationTap: _openNotifications,
                  onListingTap: (listing) => Navigator.of(context).pushNamed(
                    '/listing-detail',
                    arguments: listing,
                  ),
                )
              : const SizedBox.shrink()),
      widget.chatTab ??
          (chatProvider != null
              ? const ChatListScreen()
              : const SizedBox.shrink()),
      widget.favoritesTab ??
          (favoriteProvider != null
              ? FavoritesScreen(
                  onListingTap: (listing) => Navigator.of(context).pushNamed(
                    '/listing-detail',
                    arguments: listing,
                  ),
                )
              : const SizedBox.shrink()),
      widget.profileTab ??
          (profileProvider != null
              ? ProfileScreen(
                  activeListingsCount:
                      listingProvider?.myActiveListingsCount ?? 0,
                  favoritesCount: favoriteProvider?.count ?? 0,
                  offlineDraftsCount: draftProvider?.drafts.length ?? 0,
                  onMyListingsTap: () =>
                      Navigator.of(context).pushNamed('/my-listings'),
                  onFavoritesTap: () => _selectTab(2),
                  onOfflineDraftsTap: () =>
                      Navigator.of(context).pushNamed('/offline-drafts'),
                  onAboutTap: () => Navigator.of(context).pushNamed('/about'),
                  onSignedOut: () async {
                    await notificationProvider?.stopRealtimeListeners();
                    chatProvider?.stopRealtimeListener();
                    if (!context.mounted) return;
                    Navigator.of(context)
                        .pushNamedAndRemoveUntil('/login', (_) => false);
                  },
                )
              : const SizedBox.shrink()),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(color: AppColors.border),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 68,
            child: Row(
              children: [
                _NavSlotItem(
                  label: 'Beranda',
                  isSelected: _currentIndex == 0,
                  onTap: () => _selectTab(0),
                ),
                _NavSlotItem(
                  label: 'Chat',
                  isSelected: _currentIndex == 1,
                  onTap: () => _selectTab(1),
                ),
                Expanded(
                  child: Center(
                    child: Material(
                      color: AppColors.accent,
                      shape: const CircleBorder(),
                      elevation: 2,
                      child: InkWell(
                        onTap: _openPostListing,
                        customBorder: const CircleBorder(),
                        child: const SizedBox(
                          width: 48,
                          height: 48,
                          child: Icon(
                            Icons.add,
                            color: AppColors.surface,
                            size: 26,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                _NavSlotItem(
                  label: 'Favorit',
                  isSelected: _currentIndex == 2,
                  onTap: () => _selectTab(2),
                ),
                _NavSlotItem(
                  label: 'Profil',
                  isSelected: _currentIndex == 3,
                  onTap: () => _selectTab(3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavSlotItem extends StatelessWidget {
  const _NavSlotItem({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Center(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
