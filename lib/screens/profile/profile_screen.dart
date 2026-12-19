import 'package:flutter/material.dart';
import 'package:harmoni_market/models/profile_model.dart';
import 'package:harmoni_market/providers/profile_provider.dart';
import 'package:harmoni_market/screens/profile/about_screen.dart';
import 'package:harmoni_market/screens/profile/edit_profile_screen.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatefulWidget {
  final int activeListingsCount;
  final int favoritesCount;
  final int offlineDraftsCount;
  final VoidCallback? onMyListingsTap;
  final VoidCallback? onFavoritesTap;
  final VoidCallback? onOfflineDraftsTap;
  final VoidCallback? onAboutTap;
  final VoidCallback? onSignedOut;

  const ProfileScreen({
    super.key,
    this.activeListingsCount = 0,
    this.favoritesCount = 0,
    this.offlineDraftsCount = 0,
    this.onMyListingsTap,
    this.onFavoritesTap,
    this.onOfflineDraftsTap,
    this.onAboutTap,
    this.onSignedOut,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const Color _primaryTeal = Color(0xFF0E6B64);
  static const Color _lightTeal = Color(0xFFE6F4F1);
  static const Color _accentOrange = Color(0xFFF97316);
  static const Color _backgroundGray = Color(0xFFF8FAFB);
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
      context.read<ProfileProvider>().fetchProfile();
    });
  }

  Future<void> _confirmSignOut(ProfileProvider provider) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text(
          'Anda harus masuk kembali menggunakan email kampus untuk mengakses akun ini.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: _errorRed),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final success = await provider.signOut();
    if (!mounted) return;

    if (success) {
      if (widget.onSignedOut != null) {
        widget.onSignedOut!();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Berhasil keluar dari akun.'),
            backgroundColor: _primaryTeal,
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.errorMessage ?? 'Gagal keluar dari akun.',
          ),
          backgroundColor: _errorRed,
        ),
      );
    }
  }

  void _openEditProfile(ProfileModel profile) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => EditProfileScreen(profile: profile),
      ),
    );
  }

  void _handleMenuTap(VoidCallback? callback, String fallbackLabel) {
    if (callback != null) {
      callback();
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Menu $fallbackLabel belum dihubungkan.'),
        backgroundColor: _primaryTeal,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundGray,
      body: SafeArea(
        child: Consumer<ProfileProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading) {
              return const Center(
                child: CircularProgressIndicator(color: _primaryTeal),
              );
            }

            if (provider.errorMessage != null && provider.profile == null) {
              return _buildErrorState(
                message: provider.errorMessage!,
                onRetry: provider.fetchProfile,
              );
            }

            final profile = provider.profile;
            if (profile == null) {
              return _buildEmptyState(provider.fetchProfile);
            }

            return RefreshIndicator(
              color: _primaryTeal,
              onRefresh: provider.fetchProfile,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  if (provider.isFromCache) _buildOfflineCacheBanner(),
                  _buildHeader(profile),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                    child: Column(
                      children: [
                        _buildMenuCard(),
                        const SizedBox(height: 14),
                        _buildLogoutButton(provider),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildOfflineCacheBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: const Color(0xFFFEF3C7),
      child: const Row(
        children: [
          Icon(
            Icons.wifi_off_rounded,
            size: 16,
            color: Color(0xFF92400E),
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Mode Offline - Menampilkan data tersimpan',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF92400E),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(ProfileModel profile) {
    final majorText = profile.major?.trim();
    final nimMajor = majorText != null && majorText.isNotEmpty
        ? 'NIM ${profile.nim} · $majorText'
        : 'NIM ${profile.nim}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
      decoration: const BoxDecoration(
        color: _surfaceWhite,
        border: Border(
          bottom: BorderSide(color: _borderGray, width: 1),
        ),
      ),
      child: Column(
        children: [
          _buildAvatar(profile),
          const SizedBox(height: 14),
          Text(
            profile.fullName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: _textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            nimMajor,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13.5,
              color: _textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            profile.email,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13.5,
              color: _textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () => _openEditProfile(profile),
            style: OutlinedButton.styleFrom(
              foregroundColor: _primaryTeal,
              side: const BorderSide(color: _primaryTeal, width: 1.2),
              padding: const EdgeInsets.symmetric(
                horizontal: 22,
                vertical: 10,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              'Edit profil',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(ProfileModel profile) {
    final avatarUrl = profile.avatarUrl;
    if (avatarUrl != null && avatarUrl.trim().isNotEmpty) {
      return CircleAvatar(
        radius: 42,
        backgroundColor: _lightTeal,
        backgroundImage: NetworkImage(avatarUrl),
      );
    }

    return CircleAvatar(
      radius: 42,
      backgroundColor: _lightTeal,
      child: Text(
        profile.initial,
        style: const TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w700,
          color: _primaryTeal,
        ),
      ),
    );
  }

  Widget _buildMenuCard() {
    return Container(
      decoration: BoxDecoration(
        color: _surfaceWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _borderGray),
      ),
      child: Column(
        children: [
          _ProfileMenuItem(
            title: 'Iklan saya',
            trailingText: '${widget.activeListingsCount} aktif',
            onTap: () => _handleMenuTap(widget.onMyListingsTap, 'Iklan saya'),
          ),
          const Divider(height: 1, thickness: 1, color: _borderGray),
          _ProfileMenuItem(
            title: 'Favorit',
            trailingText: '${widget.favoritesCount}',
            onTap: () => _handleMenuTap(widget.onFavoritesTap, 'Favorit'),
          ),
          const Divider(height: 1, thickness: 1, color: _borderGray),
          _ProfileMenuItem(
            title: 'Draft offline',
            trailingText: '${widget.offlineDraftsCount}',
            trailingColor:
                widget.offlineDraftsCount > 0 ? _accentOrange : _textSecondary,
            trailingBold: widget.offlineDraftsCount > 0,
            onTap: () =>
                _handleMenuTap(widget.onOfflineDraftsTap, 'Draft offline'),
          ),
          const Divider(height: 1, thickness: 1, color: _borderGray),
          _ProfileMenuItem(
            title: 'Tentang aplikasi',
            showChevron: true,
            onTap: widget.onAboutTap ??
                () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const AboutScreen(),
                    ),
                  );
                },
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton(ProfileProvider provider) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: () => _confirmSignOut(provider),
        style: OutlinedButton.styleFrom(
          backgroundColor: _surfaceWhite,
          foregroundColor: _errorRed,
          side: const BorderSide(color: Color(0xFFFCA5A5)),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: const Text(
          'Keluar',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(VoidCallback onRetry) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.person_outline_rounded,
              size: 48,
              color: _primaryTeal,
            ),
            const SizedBox(height: 12),
            const Text(
              'Data profil belum tersedia',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryTeal,
                foregroundColor: _surfaceWhite,
              ),
              child: const Text('Muat ulang'),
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
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                color: Color(0xFFFEE2E2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.wifi_off_rounded,
                size: 30,
                color: _errorRed,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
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
}

class _ProfileMenuItem extends StatelessWidget {
  final String title;
  final String? trailingText;
  final Color trailingColor;
  final bool trailingBold;
  final bool showChevron;
  final VoidCallback onTap;

  const _ProfileMenuItem({
    required this.title,
    this.trailingText,
    this.trailingColor = const Color(0xFF6B7280),
    this.trailingBold = false,
    this.showChevron = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF111827),
                ),
              ),
            ),
            if (trailingText != null)
              Text(
                trailingText!,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight:
                      trailingBold ? FontWeight.w700 : FontWeight.w500,
                  color: trailingColor,
                ),
              ),
            if (showChevron)
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: Color(0xFF6B7280),
              ),
          ],
        ),
      ),
    );
  }
}
