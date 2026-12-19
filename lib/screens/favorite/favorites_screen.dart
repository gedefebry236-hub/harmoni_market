import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/favorite_model.dart';
import '../../models/listing_model.dart';
import '../../providers/favorite_provider.dart';
import '../../widgets/listing_card.dart';
import '../home/listing_detail_screen.dart';
import '../profile/seller_profile_screen.dart';

class FavoritesScreen extends StatefulWidget {
  final String? userId;
  final ValueChanged<ListingModel>? onListingTap;

  const FavoritesScreen({
    super.key,
    this.userId,
    this.onListingTap,
  });

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  static const Color _primaryTeal = Color(0xFF0E6B64);
  static const Color _lightTeal = Color(0xFFE6F4F1);
  static const Color _priceDropColor = Color(0xFFC2410C);
  static const Color _background = Color(0xFFF8FAFB);
  static const Color _borderColor = Color(0xFFE5E7EB);
  static const Color _textPrimary = Color(0xFF111827);
  static const Color _textSecondary = Color(0xFF6B7280);
  static const Color _placeholderBg = Color(0xFFEAECEF);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      context.read<FavoriteProvider>().loadFavorites(userId: widget.userId);
    });
  }

  Future<void> _handleRemove(FavoriteProvider provider, String listingId) async {
    final success = await provider.removeFavorite(
      listingId,
      userId: widget.userId,
    );
    if (!mounted) {
      return;
    }
    if (!success) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Gagal menghapus dari favorit. Coba lagi.'),
          ),
        );
    }
  }

  void _openListingDetail(FavoriteModel favorite, FavoriteProvider provider) {
    final listing = favorite.listing;
    if (listing == null) {
      return;
    }

    if (widget.onListingTap != null) {
      widget.onListingTap!(listing);
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ListingDetailScreen(
          listing: listing,
          sellerName: favorite.sellerName,
          initialIsFavorite: provider.isFavorite(listing.id),
          onToggleFavorite: (item) => provider.toggleFavorite(
            item,
            userId: widget.userId,
          ),
          onOpenSellerProfile: (sellerId) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SellerProfileScreen(
                  sellerId: sellerId,
                  initialName: favorite.sellerName,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FavoriteProvider>();

    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(provider.count),
            const Divider(height: 1, thickness: 1, color: _borderColor),
            Expanded(
              child: RefreshIndicator(
                color: _primaryTeal,
                onRefresh: () => provider.loadFavorites(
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

  Widget _buildHeader(int count) {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Favorit',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: _textPrimary,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '$count barang disimpan',
            style: const TextStyle(
              fontSize: 14,
              color: _textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(FavoriteProvider provider) {
    if (provider.isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: _primaryTeal),
            SizedBox(height: 12),
            Text(
              'Memuat favorit...',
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
        title: 'Gagal memuat favorit',
        message: provider.errorMessage ?? 'Terjadi kesalahan koneksi.',
        actionLabel: 'Coba lagi',
        onAction: () => provider.loadFavorites(
          userId: widget.userId,
          forceRefresh: true,
        ),
      );
    }

    if (provider.isEmpty) {
      return const _ScrollableStatus(
        icon: Icons.bookmark_border_rounded,
        iconColor: _primaryTeal,
        iconBg: _lightTeal,
        title: 'Belum ada barang favorit',
        message: 'Simpan barang yang kamu minati agar mudah ditemukan kembali.',
      );
    }

    final items = provider.favorites;
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final favorite = items[index];
        return _FavoriteCard(
          favorite: favorite,
          isRemoving: provider.isBusy(favorite.listingId),
          onTap: () => _openListingDetail(favorite, provider),
          onRemove: () => _handleRemove(provider, favorite.listingId),
        );
      },
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  final FavoriteModel favorite;
  final bool isRemoving;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _FavoriteCard({
    required this.favorite,
    required this.isRemoving,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final listing = favorite.listing;
    final title = listing?.title ?? 'Barang tidak tersedia';
    final price = listing?.price ?? 0;
    final priceDrop = favorite.priceDrop;
    final imageUrl = listing != null && listing.imageUrls.isNotEmpty
        ? listing.imageUrls.first
        : null;
    final hasValidUrl = imageUrl != null &&
        (imageUrl.startsWith('http://') || imageUrl.startsWith('https://'));

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: listing == null ? null : onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _FavoritesScreenState._borderColor),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 88,
                  height: 88,
                  color: _FavoritesScreenState._placeholderBg,
                  alignment: Alignment.center,
                  child: hasValidUrl
                      ? Image.network(
                          imageUrl,
                          width: 88,
                          height: 88,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Text(
                            'Foto',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: _FavoritesScreenState._textSecondary,
                            ),
                          ),
                        )
                      : const Text(
                          'Foto',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: _FavoritesScreenState._textSecondary,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: _FavoritesScreenState._textPrimary,
                              height: 1.25,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: isRemoving ? null : onRemove,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _FavoritesScreenState._textPrimary,
                            side: const BorderSide(
                              color: _FavoritesScreenState._borderColor,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            minimumSize: const Size(0, 34),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            'Hapus',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ListingCard.formatRupiah(price),
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: _FavoritesScreenState._primaryTeal,
                      ),
                    ),
                    if (favorite.sellerName != null &&
                        favorite.sellerName!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Dijual oleh ${favorite.sellerName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: _FavoritesScreenState._textSecondary,
                        ),
                      ),
                    ],
                    if (priceDrop != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Harga turun ${ListingCard.formatRupiah(priceDrop)}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: _FavoritesScreenState._priceDropColor,
                        ),
                      ),
                    ],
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
                        color: _FavoritesScreenState._textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        color: _FavoritesScreenState._textSecondary,
                        height: 1.4,
                      ),
                    ),
                    if (actionLabel != null && onAction != null) ...[
                      const SizedBox(height: 18),
                      ElevatedButton(
                        onPressed: onAction,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _FavoritesScreenState._primaryTeal,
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
