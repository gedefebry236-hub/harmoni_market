import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../widgets/empty_state_view.dart';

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

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      widget.homeTab ??
          const _ShellTabPlaceholder(
            title: 'Beranda',
            subtitle: 'Daftar barang kampus akan tampil di sini.',
            icon: Icons.storefront_outlined,
          ),
      widget.chatTab ??
          const _ShellTabPlaceholder(
            title: 'Chat',
            subtitle: 'Percakapan dengan penjual dan pembeli tampil di sini.',
            icon: Icons.chat_bubble_outline,
          ),
      widget.favoritesTab ??
          const _ShellTabPlaceholder(
            title: 'Favorit',
            subtitle: 'Barang yang kamu simpan tampil di sini.',
            icon: Icons.favorite_border,
          ),
      widget.profileTab ??
          const _ShellTabPlaceholder(
            title: 'Profil',
            subtitle: 'Informasi akun mahasiswa tampil di sini.',
            icon: Icons.person_outline,
          ),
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

class _ShellTabPlaceholder extends StatelessWidget {
  const _ShellTabPlaceholder({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: EmptyStateView(
        title: title,
        subtitle: subtitle,
        icon: icon,
      ),
    );
  }
}
