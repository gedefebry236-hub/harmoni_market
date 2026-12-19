import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/listing_model.dart';
import '../../providers/listing_provider.dart';
import '../../widgets/listing_card.dart';

class HomeScreen extends StatefulWidget {
  final String userName;
  final int unreadNotifications;
  final VoidCallback? onNotificationTap;
  final ValueChanged<ListingModel>? onListingTap;

  const HomeScreen({
    super.key,
    this.userName = 'Mahasiswa',
    this.unreadNotifications = 0,
    this.onNotificationTap,
    this.onListingTap,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color _primaryTeal = Color(0xFF0E6B64);
  static const Color _lightTeal = Color(0xFFE6F4F1);
  static const Color _accentOrange = Color(0xFFF97316);
  static const Color _background = Color(0xFFF8FAFB);
  static const Color _borderColor = Color(0xFFE5E7EB);
  static const Color _textPrimary = Color(0xFF111827);
  static const Color _textSecondary = Color(0xFF6B7280);
  static const Color _warningBg = Color(0xFFFEF3C7);
  static const Color _warningText = Color(0xFF92400E);

  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final provider = context.read<ListingProvider>();
      _searchController.text = provider.searchQuery;
      provider.loadListings();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String get _firstName {
    final trimmed = widget.userName.trim();
    if (trimmed.isEmpty) {
      return 'Mahasiswa';
    }
    return trimmed.split(RegExp(r'\s+')).first;
  }

  String get _initial => _firstName.characters.first.toUpperCase();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ListingProvider>();

    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(provider),
            const Divider(height: 1, thickness: 1, color: _borderColor),
            if (provider.isOfflineCache) _buildOfflineBanner(provider),
            Expanded(
              child: RefreshIndicator(
                color: _primaryTeal,
                onRefresh: () => provider.loadListings(forceRefresh: true),
                child: _buildBody(provider),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ListingProvider provider) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Halo, $_firstName',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        color: _textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Temukan barang kampus',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: _textPrimary,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _NotificationButton(
                unreadCount: widget.unreadNotifications,
                onTap: widget.onNotificationTap,
              ),
              const SizedBox(width: 8),
              CircleAvatar(
                radius: 21,
                backgroundColor: _lightTeal,
                child: Text(
                  _initial,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: _primaryTeal,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _searchController,
            onChanged: provider.setSearchQuery,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Cari buku, laptop, perabot...',
              hintStyle: const TextStyle(
                color: _textSecondary,
                fontSize: 14.5,
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: _textSecondary,
                size: 22,
              ),
              suffixIcon: provider.searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        color: _textSecondary,
                        size: 20,
                      ),
                      onPressed: () {
                        _searchController.clear();
                        provider.setSearchQuery('');
                      },
                    )
                  : null,
              filled: true,
              fillColor: _background,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: _borderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: _borderColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: _primaryTeal, width: 1.4),
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: ListingProvider.categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = ListingProvider.categories[index];
                final isSelected = provider.selectedCategory == category;
                return _CategoryChip(
                  label: category,
                  isSelected: isSelected,
                  onTap: () => provider.setCategory(category),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOfflineBanner(ListingProvider provider) {
    return Container(
      width: double.infinity,
      color: _warningBg,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          const Icon(
            Icons.wifi_off_rounded,
            size: 18,
            color: _warningText,
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Koneksi terputus. Menampilkan data iklan terakhir yang tersimpan.',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: _warningText,
              ),
            ),
          ),
          TextButton(
            onPressed: () => provider.loadListings(forceRefresh: true),
            style: TextButton.styleFrom(
              foregroundColor: _warningText,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: const Size(0, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'Muat ulang',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(ListingProvider provider) {
    if (provider.isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: _primaryTeal),
            SizedBox(height: 12),
            Text(
              'Memuat iklan...',
              style: TextStyle(fontSize: 14, color: _textSecondary),
            ),
          ],
        ),
      );
    }

    if (provider.hasError) {
      return _ScrollableStatusView(
        icon: Icons.cloud_off_rounded,
        iconColor: const Color(0xFFDC2626),
        iconBg: const Color(0xFFFEE2E2),
        title: 'Gagal memuat iklan',
        message: provider.errorMessage ?? 'Terjadi kesalahan koneksi.',
        actionLabel: 'Coba lagi',
        onAction: () => provider.loadListings(forceRefresh: true),
      );
    }

    if (provider.isEmpty) {
      final hasFilters = provider.hasActiveFilters;
      return _ScrollableStatusView(
        icon: Icons.search_off_rounded,
        iconColor: _primaryTeal,
        iconBg: _lightTeal,
        title: 'Tidak ada hasil',
        message: hasFilters
            ? 'Coba ubah kata kunci atau pilih kategori lain.'
            : 'Belum ada iklan aktif saat ini. Tarik ke bawah untuk memuat ulang.',
        actionLabel: hasFilters ? 'Reset filter' : null,
        onAction: hasFilters
            ? () {
                _searchController.clear();
                provider.clearFilters();
              }
            : null,
      );
    }

    final items = provider.listings;
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final listing = items[index];
        return ListingCard(
          listing: listing,
          onTap: widget.onListingTap != null
              ? () => widget.onListingTap!(listing)
              : null,
        );
      },
    );
  }
}

class _NotificationButton extends StatelessWidget {
  final int unreadCount;
  final VoidCallback? onTap;

  const _NotificationButton({
    required this.unreadCount,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          onPressed: onTap,
          tooltip: 'Notifikasi',
          icon: const Icon(
            Icons.notifications_none_rounded,
            color: _HomeScreenState._textPrimary,
            size: 25,
          ),
          style: IconButton.styleFrom(
            backgroundColor: _HomeScreenState._background,
            shape: const CircleBorder(
              side: BorderSide(color: _HomeScreenState._borderColor),
            ),
            fixedSize: const Size(42, 42),
          ),
        ),
        if (unreadCount > 0)
          Positioned(
            right: 2,
            top: 2,
            child: Container(
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: _HomeScreenState._accentOrange,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              alignment: Alignment.center,
              child: Text(
                unreadCount > 9 ? '9+' : '$unreadCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  height: 1,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? _HomeScreenState._primaryTeal : Colors.white,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isSelected
                  ? _HomeScreenState._primaryTeal
                  : _HomeScreenState._borderColor,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? Colors.white : _HomeScreenState._textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _ScrollableStatusView extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _ScrollableStatusView({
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
                        color: _HomeScreenState._textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        color: _HomeScreenState._textSecondary,
                        height: 1.4,
                      ),
                    ),
                    if (actionLabel != null && onAction != null) ...[
                      const SizedBox(height: 18),
                      ElevatedButton(
                        onPressed: onAction,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _HomeScreenState._primaryTeal,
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
