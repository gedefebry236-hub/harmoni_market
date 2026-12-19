import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/listing_model.dart';
import '../../providers/chat_provider.dart';
import '../../providers/favorite_provider.dart';
import '../../providers/listing_provider.dart';
import '../../widgets/listing_card.dart';
import '../chat/chat_room_screen.dart';
import '../profile/seller_profile_screen.dart';

class ListingDetailScreen extends StatefulWidget {
  final ListingModel listing;
  final String? sellerName;
  final String? sellerMajor;
  final String? sellerAvatarUrl;
  final bool initialIsFavorite;
  final Future<bool> Function(ListingModel listing)? onToggleFavorite;
  final Future<void> Function(ListingModel listing)? onChatSeller;
  final ValueChanged<String>? onOpenSellerProfile;
  final ValueChanged<ListingModel>? onViewMap;

  const ListingDetailScreen({
    super.key,
    required this.listing,
    this.sellerName,
    this.sellerMajor,
    this.sellerAvatarUrl,
    this.initialIsFavorite = false,
    this.onToggleFavorite,
    this.onChatSeller,
    this.onOpenSellerProfile,
    this.onViewMap,
  });

  @override
  State<ListingDetailScreen> createState() => _ListingDetailScreenState();
}

class _ListingDetailScreenState extends State<ListingDetailScreen> {
  static const Color _primaryTeal = Color(0xFF0E6B64);
  static const Color _lightTeal = Color(0xFFE6F4F1);
  static const Color _accentOrange = Color(0xFFF97316);
  static const Color _borderColor = Color(0xFFE5E7EB);
  static const Color _textPrimary = Color(0xFF111827);
  static const Color _textSecondary = Color(0xFF6B7280);
  static const Color _chipNeutralBg = Color(0xFFF3F4F6);
  static const Color _placeholderBg = Color(0xFFE5E7EB);

  late final PageController _pageController;
  late bool _isFavorite;
  late String _sellerName;
  late String _sellerMajor;
  String? _sellerAvatarUrl;
  int _currentPage = 0;
  bool _isFavoriteLoading = false;
  bool _isChatLoading = false;
  bool _isSellerLoading = false;

  List<String> get _carouselImages =>
      widget.listing.imageUrls.take(3).toList();

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _isFavorite = widget.initialIsFavorite;
    _sellerName = (widget.sellerName?.trim().isNotEmpty ?? false)
        ? widget.sellerName!.trim()
        : 'Penjual Kampus';
    _sellerMajor = (widget.sellerMajor?.trim().isNotEmpty ?? false)
        ? widget.sellerMajor!.trim()
        : 'Mahasiswa Undiksha';
    _sellerAvatarUrl = widget.sellerAvatarUrl;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _loadInitialData();
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    try {
      final favProvider = context.read<FavoriteProvider>();
      final isFav = favProvider.isFavorite(widget.listing.id);
      if (isFav != _isFavorite && mounted) {
        setState(() => _isFavorite = isFav);
      }
    } catch (_) {}

    final provider = context.read<ListingProvider>();
    provider.incrementViewsCount(widget.listing.id);

    if (widget.sellerName != null && widget.sellerName!.trim().isNotEmpty) {
      return;
    }

    if (widget.listing.sellerId.isEmpty) {
      return;
    }

    setState(() => _isSellerLoading = true);
    final summary = await provider.fetchSellerSummary(widget.listing.sellerId);
    if (!mounted) {
      return;
    }

    setState(() {
      _isSellerLoading = false;
      if (summary != null) {
        final name = (summary['full_name'] ?? '').toString().trim();
        final major = (summary['major'] ?? '').toString().trim();
        final avatar = (summary['avatar_url'] ?? '').toString().trim();
        if (name.isNotEmpty) {
          _sellerName = name;
        }
        if (major.isNotEmpty) {
          _sellerMajor = major;
        }
        if (avatar.isNotEmpty) {
          _sellerAvatarUrl = avatar;
        }
      }
    });
  }

  String get _sellerInitial {
    final trimmed = _sellerName.trim();
    if (trimmed.isEmpty) {
      return 'P';
    }
    return trimmed.characters.first.toUpperCase();
  }

  Future<void> _handleToggleFavorite() async {
    if (_isFavoriteLoading) {
      return;
    }

    setState(() => _isFavoriteLoading = true);
    try {
      final result = widget.onToggleFavorite != null
          ? await widget.onToggleFavorite!(widget.listing)
          : await context.read<FavoriteProvider>().toggleFavorite(widget.listing);
      if (!mounted) {
        return;
      }
      setState(() => _isFavorite = result);
      _showSnackBar(
        result
            ? 'Barang ditambahkan ke favorit.'
            : 'Barang dihapus dari favorit.',
      );
    } on PostgrestException catch (e) {
      if (!mounted) {
        return;
      }
      _showSnackBar('Gagal memperbarui status favorit: ${e.message}');
    } catch (_) {
      if (!mounted) {
        return;
      }
      _showSnackBar('Gagal memperbarui status favorit. Coba lagi.');
    } finally {
      if (mounted) {
        setState(() => _isFavoriteLoading = false);
      }
    }
  }

  Future<void> _handleChatSeller() async {
    if (_isChatLoading) {
      return;
    }

    if (widget.onChatSeller != null) {
      setState(() => _isChatLoading = true);
      try {
        await widget.onChatSeller!(widget.listing);
      } catch (_) {
        if (!mounted) {
          return;
        }
        _showSnackBar('Gagal membuka percakapan dengan penjual.');
      } finally {
        if (mounted) {
          setState(() => _isChatLoading = false);
        }
      }
      return;
    }

    final chatProvider = context.read<ChatProvider>();
    if (chatProvider.currentUserId == widget.listing.sellerId) {
      _showSnackBar('Ini adalah iklan milikmu sendiri.');
      return;
    }

    setState(() => _isChatLoading = true);
    try {
      final conversation = await chatProvider.getOrCreateConversation(
        listingId: widget.listing.id,
        sellerId: widget.listing.sellerId,
      );
      if (!mounted || conversation == null) {
        return;
      }
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ChatRoomScreen(conversation: conversation),
        ),
      );
    } on PostgrestException catch (e) {
      if (!mounted) {
        return;
      }
      _showSnackBar('Gagal membuka percakapan: ${e.message}');
    } catch (_) {
      if (!mounted) {
        return;
      }
      _showSnackBar('Gagal membuka percakapan dengan penjual.');
    } finally {
      if (mounted) {
        setState(() => _isChatLoading = false);
      }
    }
  }

  void _handleOpenSellerProfile() {
    if (widget.onOpenSellerProfile != null) {
      widget.onOpenSellerProfile!(widget.listing.sellerId);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SellerProfileScreen(
          sellerId: widget.listing.sellerId,
          initialName: _sellerName,
          initialMajor: _sellerMajor,
          initialAvatarUrl: _sellerAvatarUrl,
        ),
      ),
    );
  }

  void _handleViewMap() {
    if (widget.onViewMap != null) {
      widget.onViewMap!(widget.listing);
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: _borderColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFF7ED),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.location_on_rounded,
                        color: _accentOrange,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Titik COD',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: _textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.listing.codLocationName.isEmpty
                                ? 'Lokasi belum ditentukan'
                                : widget.listing.codLocationName,
                            style: const TextStyle(
                              fontSize: 14,
                              color: _textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFB),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _borderColor),
                  ),
                  child: Text(
                    'Koordinat: ${widget.listing.codLat.toStringAsFixed(5)}, ${widget.listing.codLng.toStringAsFixed(5)}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: _textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryTeal,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Tutup',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final listing = widget.listing;
    final priceDrop = listing.priceDrop;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCarousel(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          listing.title,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: _textPrimary,
                            height: 1.25,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              ListingCard.formatRupiah(listing.price),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: _primaryTeal,
                              ),
                            ),
                            if (priceDrop != null) ...[
                              const SizedBox(width: 10),
                              Text(
                                ListingCard.formatRupiah(
                                  listing.previousPrice!,
                                ),
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: _textSecondary,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _InfoChip(
                              label: listing.category.isEmpty
                                  ? 'Lainnya'
                                  : listing.category,
                              backgroundColor: _lightTeal,
                              textColor: _primaryTeal,
                            ),
                            _InfoChip(
                              label:
                                  'Kondisi: ${listing.condition.isEmpty ? '-' : listing.condition}',
                              backgroundColor: _chipNeutralBg,
                              textColor: const Color(0xFF374151),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Deskripsi',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: _textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          listing.description.trim().isEmpty
                              ? 'Penjual belum menambahkan deskripsi.'
                              : listing.description.trim(),
                          style: const TextStyle(
                            fontSize: 14.5,
                            color: Color(0xFF374151),
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 20),
                        _buildSellerCard(),
                        const SizedBox(height: 12),
                        _buildCodCard(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildCarousel() {
    final images = _carouselImages;
    final pageCount = images.isEmpty ? 1 : images.length;

    return SizedBox(
      height: 280,
      width: double.infinity,
      child: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: pageCount,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemBuilder: (context, index) {
              if (images.isEmpty) {
                return _buildCarouselPlaceholder('Foto barang (carousel)');
              }

              final url = images[index];
              final isValidUrl =
                  url.startsWith('http://') || url.startsWith('https://');
              if (!isValidUrl) {
                return _buildCarouselPlaceholder('Foto ${index + 1}');
              }

              return Container(
                color: _placeholderBg,
                child: Image.network(
                  url,
                  width: double.infinity,
                  height: 280,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) {
                      return child;
                    }
                    return const Center(
                      child: CircularProgressIndicator(color: _primaryTeal),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) =>
                      _buildCarouselPlaceholder('Gagal memuat foto'),
                ),
              );
            },
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 12,
            child: Material(
              color: Colors.white.withValues(alpha: 0.92),
              shape: const CircleBorder(),
              child: IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                tooltip: 'Kembali',
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: _textPrimary,
                ),
              ),
            ),
          ),
          if (pageCount > 1) ...[
            Positioned(
              right: 12,
              bottom: 12,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${_currentPage + 1}/$pageCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 14,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(pageCount, (index) {
                  final isActive = index == _currentPage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: isActive ? 18 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: isActive
                          ? _primaryTeal
                          : Colors.white.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCarouselPlaceholder(String label) {
    return Container(
      color: _placeholderBg,
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.image_outlined,
            size: 40,
            color: _textSecondary,
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: _textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSellerCard() {
    final hasAvatar = _sellerAvatarUrl != null &&
        (_sellerAvatarUrl!.startsWith('http://') ||
            _sellerAvatarUrl!.startsWith('https://'));

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: _handleOpenSellerProfile,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _borderColor),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 23,
                backgroundColor: _lightTeal,
                backgroundImage:
                    hasAvatar ? NetworkImage(_sellerAvatarUrl!) : null,
                child: hasAvatar
                    ? null
                    : Text(
                        _sellerInitial,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: _primaryTeal,
                        ),
                      ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isSellerLoading ? 'Memuat penjual...' : _sellerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: _textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            _sellerMajor,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              color: _textSecondary,
                            ),
                          ),
                        ),
                        const Text(
                          ' · ',
                          style: TextStyle(
                            fontSize: 13,
                            color: _textSecondary,
                          ),
                        ),
                        const Text(
                          'Lihat profil',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: _primaryTeal,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: _textSecondary,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCodCard() {
    final locationName = widget.listing.codLocationName.trim().isEmpty
        ? 'Titik COD belum ditentukan'
        : widget.listing.codLocationName.trim();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Titik COD',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  locationName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: _textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: _handleViewMap,
            style: TextButton.styleFrom(
              foregroundColor: _primaryTeal,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            ),
            child: const Text(
              'Lihat peta',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: _borderColor)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            OutlinedButton.icon(
              onPressed: _isFavoriteLoading ? null : _handleToggleFavorite,
              icon: _isFavoriteLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: _primaryTeal,
                      ),
                    )
                  : Icon(
                      _isFavorite
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      size: 19,
                      color: _isFavorite ? _primaryTeal : _textPrimary,
                    ),
              label: Text(
                _isFavorite ? 'Disimpan' : 'Simpan',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: _isFavorite ? _primaryTeal : _textPrimary,
                ),
              ),
              style: OutlinedButton.styleFrom(
                backgroundColor: _isFavorite ? _lightTeal : Colors.white,
                side: BorderSide(
                  color: _isFavorite ? _primaryTeal : _borderColor,
                ),
                minimumSize: const Size(116, 50),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: _isChatLoading ? null : _handleChatSeller,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryTeal,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  minimumSize: const Size(0, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _isChatLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Chat penjual',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;

  const _InfoChip({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}
