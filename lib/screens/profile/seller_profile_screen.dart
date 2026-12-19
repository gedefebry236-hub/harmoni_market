import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/listing_model.dart';
import '../../providers/listing_provider.dart';
import '../../widgets/listing_card.dart';
import '../home/listing_detail_screen.dart';

class SellerProfileScreen extends StatefulWidget {
  final String sellerId;
  final String? initialName;
  final String? initialMajor;
  final String? initialAvatarUrl;
  final ValueChanged<ListingModel>? onListingTap;

  const SellerProfileScreen({
    super.key,
    required this.sellerId,
    this.initialName,
    this.initialMajor,
    this.initialAvatarUrl,
    this.onListingTap,
  });

  @override
  State<SellerProfileScreen> createState() => _SellerProfileScreenState();
}

class _SellerProfileScreenState extends State<SellerProfileScreen> {
  static const Color _primaryTeal = Color(0xFF0E6B64);
  static const Color _background = Color(0xFFF8FAFB);
  static const Color _borderColor = Color(0xFFE5E7EB);
  static const Color _textPrimary = Color(0xFF111827);
  static const Color _textSecondary = Color(0xFF6B7280);
  static const Color _avatarBg = Color(0xFFFEF3C7);
  static const Color _avatarText = Color(0xFF92400E);
  static const Color _placeholderBg = Color(0xFFEAECEF);

  static const List<String> _months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  SellerProfileData? _data;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _loadSellerProfile();
    });
  }

  Future<void> _loadSellerProfile() async {
    if (widget.sellerId.trim().isEmpty) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'ID penjual tidak ditemukan.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await context
          .read<ListingProvider>()
          .loadSellerProfileData(widget.sellerId);
      if (!mounted) {
        return;
      }
      setState(() {
        _data = result;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isLoading = false;
        _errorMessage =
            'Tidak dapat memuat profil penjual. Periksa koneksi internetmu lalu coba lagi.';
      });
    }
  }

  String _formatJoinDate(DateTime? date) {
    if (date == null) {
      return 'Bergabung di Harmoni Market';
    }
    return 'Bergabung ${_months[date.month - 1]} ${date.year}';
  }

  String _initialFor(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return 'P';
    }
    return trimmed.characters.first.toUpperCase();
  }

  void _openListingDetail(ListingModel listing) {
    if (widget.onListingTap != null) {
      widget.onListingTap!(listing);
      return;
    }

    final data = _data;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ListingDetailScreen(
          listing: listing,
          sellerName: data?.fullName ?? widget.initialName,
          sellerMajor: data?.major ?? widget.initialMajor,
          sellerAvatarUrl: data?.avatarUrl ?? widget.initialAvatarUrl,
          onOpenSellerProfile: (_) => Navigator.of(context).maybePop(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          tooltip: 'Kembali',
          icon: const Icon(Icons.arrow_back_rounded, color: _textPrimary),
        ),
        title: const Text(
          'Profil penjual',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: _textPrimary,
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: _borderColor),
        ),
      ),
      body: RefreshIndicator(
        color: _primaryTeal,
        onRefresh: _loadSellerProfile,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: _primaryTeal),
            SizedBox(height: 12),
            Text(
              'Memuat profil penjual...',
              style: TextStyle(fontSize: 14, color: _textSecondary),
            ),
          ],
        ),
      );
    }

    if (_errorMessage != null || _data == null) {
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
                        decoration: const BoxDecoration(
                          color: Color(0xFFFEE2E2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.cloud_off_rounded,
                          size: 32,
                          color: Color(0xFFDC2626),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Gagal memuat profil penjual',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: _textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _errorMessage ?? 'Terjadi kesalahan.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          color: _textSecondary,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 18),
                      ElevatedButton(
                        onPressed: _loadSellerProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryTeal,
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
                        child: const Text(
                          'Coba lagi',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    }

    final data = _data!;
    final activeListings = data.activeListings;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        _buildProfileHeader(data),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Iklan aktif',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: _textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              if (activeListings.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 28,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _borderColor),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.inventory_2_outlined,
                        size: 36,
                        color: _textSecondary,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Belum ada iklan aktif',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: _textPrimary,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Penjual ini sedang tidak menawarkan barang aktif.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5,
                          color: _textSecondary,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: activeListings.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final listing = activeListings[index];
                    return _SellerListingCard(
                      listing: listing,
                      onTap: () => _openListingDetail(listing),
                    );
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProfileHeader(SellerProfileData data) {
    final avatarUrl = data.avatarUrl;
    final hasAvatar = avatarUrl != null &&
        (avatarUrl.startsWith('http://') || avatarUrl.startsWith('https://'));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: _borderColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: _avatarBg,
                backgroundImage: hasAvatar ? NetworkImage(avatarUrl) : null,
                child: hasAvatar
                    ? null
                    : Text(
                        _initialFor(data.fullName),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: _avatarText,
                        ),
                      ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.fullName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: _textPrimary,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${data.major} · ${_formatJoinDate(data.createdAt)}',
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: _textSecondary,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (data.bio.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              data.bio,
              style: const TextStyle(
                fontSize: 14.5,
                color: Color(0xFF374151),
                height: 1.45,
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              _StatText(
                count: data.activeListings.length,
                label: 'iklan aktif',
              ),
              const SizedBox(width: 18),
              _StatText(
                count: data.soldCount,
                label: 'terjual',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatText extends StatelessWidget {
  final int count;
  final String label;

  const _StatText({
    required this.count,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$count ',
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: _SellerProfileScreenState._textPrimary,
            ),
          ),
          TextSpan(
            text: label,
            style: const TextStyle(
              fontSize: 14.5,
              color: _SellerProfileScreenState._textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SellerListingCard extends StatelessWidget {
  final ListingModel listing;
  final VoidCallback onTap;

  const _SellerListingCard({
    required this.listing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl =
        listing.imageUrls.isNotEmpty ? listing.imageUrls.first : null;
    final hasValidUrl = imageUrl != null &&
        (imageUrl.startsWith('http://') || imageUrl.startsWith('https://'));

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _SellerProfileScreenState._borderColor),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 82,
                  height: 82,
                  color: _SellerProfileScreenState._placeholderBg,
                  alignment: Alignment.center,
                  child: hasValidUrl
                      ? Image.network(
                          imageUrl,
                          width: 82,
                          height: 82,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Text(
                            'Foto',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: _SellerProfileScreenState._textSecondary,
                            ),
                          ),
                        )
                      : const Text(
                          'Foto',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: _SellerProfileScreenState._textSecondary,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      listing.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: _SellerProfileScreenState._textPrimary,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      ListingCard.formatRupiah(listing.price),
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: _SellerProfileScreenState._primaryTeal,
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
