import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/listing_provider.dart';
import 'listing_form_screen.dart';
import 'pick_cod_screen.dart';

class _MyListingColors {
  static const Color primary = Color(0xFF0E6B64);
  static const Color accent = Color(0xFFF97316);
  static const Color background = Color(0xFFF8FAFB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE5E7EB);
  static const Color buttonBorder = Color(0xFFD1D5DB);
  static const Color placeholderBg = Color(0xFFE5E7EB);
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color error = Color(0xFFDC2626);
  static const Color lightTeal = Color(0xFFE6F4F1);
}

class MyListingItem {
  const MyListingItem({
    required this.id,
    required this.sellerId,
    required this.title,
    required this.price,
    required this.category,
    this.condition = 'Bekas baik',
    required this.description,
    this.imageUrls = const [],
    required this.codLocation,
    this.status = statusActive,
    this.viewsCount = 0,
    this.chatsCount = 0,
  });

  static const String statusActive = 'active';
  static const String statusSold = 'sold';

  final String id;
  final String sellerId;
  final String title;
  final int price;
  final String category;
  final String condition;
  final String description;
  final List<String> imageUrls;
  final CodLocationData codLocation;
  final String status;
  final int viewsCount;
  final int chatsCount;

  bool get isSold => status == statusSold;

  MyListingItem copyWith({
    String? id,
    String? sellerId,
    String? title,
    int? price,
    String? category,
    String? condition,
    String? description,
    List<String>? imageUrls,
    CodLocationData? codLocation,
    String? status,
    int? viewsCount,
    int? chatsCount,
  }) {
    return MyListingItem(
      id: id ?? this.id,
      sellerId: sellerId ?? this.sellerId,
      title: title ?? this.title,
      price: price ?? this.price,
      category: category ?? this.category,
      condition: condition ?? this.condition,
      description: description ?? this.description,
      imageUrls: imageUrls ?? this.imageUrls,
      codLocation: codLocation ?? this.codLocation,
      status: status ?? this.status,
      viewsCount: viewsCount ?? this.viewsCount,
      chatsCount: chatsCount ?? this.chatsCount,
    );
  }

  ListingFormData toFormData() {
    return ListingFormData(
      id: id,
      title: title,
      price: price,
      category: category,
      condition: condition,
      description: description,
      existingImageUrls: imageUrls,
      codLocation: codLocation,
    );
  }
}

class MyListingsScreen extends StatefulWidget {
  const MyListingsScreen({
    super.key,
    this.currentUserId,
    this.initialListings = const [],
    this.onLoadListings,
    this.onMarkAsSold,
    this.onDeleteListing,
    this.onSubmitListing,
    this.onSaveDraft,
    this.onEditListing,
  });

  final String? currentUserId;
  final List<MyListingItem> initialListings;
  final Future<List<MyListingItem>> Function()? onLoadListings;
  final Future<void> Function(String listingId)? onMarkAsSold;
  final Future<void> Function(String listingId)? onDeleteListing;
  final Future<void> Function(ListingFormData data)? onSubmitListing;
  final Future<void> Function(ListingFormData data)? onSaveDraft;
  final Future<void> Function(MyListingItem item)? onEditListing;

  @override
  State<MyListingsScreen> createState() => _MyListingsScreenState();
}

class _MyListingsScreenState extends State<MyListingsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  List<MyListingItem> _listings = [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _processingId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _listings = _filterByOwner(widget.initialListings);
    if (widget.onLoadListings != null || widget.initialListings.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _loadListings();
        }
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<MyListingItem> _filterByOwner(List<MyListingItem> items) {
    final userId = widget.currentUserId;
    if (userId == null || userId.isEmpty) {
      return List<MyListingItem>.from(items);
    }
    return items.where((item) => item.sellerId == userId).toList();
  }

  List<MyListingItem> get _activeListings =>
      _listings.where((item) => !item.isSold).toList();

  List<MyListingItem> get _soldListings =>
      _listings.where((item) => item.isSold).toList();

  String _formatRupiah(int amount) {
    final digits = amount.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final positionFromEnd = digits.length - i;
      buffer.write(digits[i]);
      if (positionFromEnd > 1 && positionFromEnd % 3 == 1) {
        buffer.write('.');
      }
    }
    return 'Rp $buffer';
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor:
              isError ? _MyListingColors.error : _MyListingColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _loadListings() async {
    final loader = widget.onLoadListings;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final List<MyListingItem> result;
      if (loader != null) {
        result = await loader();
      } else {
        final provider = context.read<ListingProvider>();
        final models = await provider.fetchMyListings();
        final chatCounts = provider.myListingChatCounts;
        result = models
            .map(
              (m) => MyListingItem(
                id: m.id,
                sellerId: m.sellerId,
                title: m.title,
                price: m.price,
                category: m.category,
                condition: m.condition,
                description: m.description,
                imageUrls: m.imageUrls,
                codLocation: CodLocationData(
                  name: m.codLocationName,
                  lat: m.codLat,
                  lng: m.codLng,
                ),
                status: m.status,
                viewsCount: m.viewsCount,
                chatsCount: chatCounts[m.id] ?? 0,
              ),
            )
            .toList();
      }
      if (!mounted) return;
      setState(() {
        _listings = _filterByOwner(result);
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage =
            'Gagal memuat daftar iklan. Periksa koneksi lalu coba lagi.';
      });
    }
  }

  Future<CodLocationData?> _openCodPicker(CodLocationData current) {
    return Navigator.of(context).push<CodLocationData>(
      MaterialPageRoute(
        builder: (_) => PickCodScreen(initialLocation: current),
      ),
    );
  }

  Future<void> _handleCreateListing() async {
    final result = await Navigator.of(context).push<ListingFormData>(
      MaterialPageRoute(
        builder: (_) => ListingFormScreen(
          onSubmit: widget.onSubmitListing,
          onSaveDraft: widget.onSaveDraft,
          onPickCodLocation: _openCodPicker,
        ),
      ),
    );

    if (result != null && mounted) {
      await _loadListings();
    }
  }

  Future<void> _handleEditListing(MyListingItem item) async {
    if (widget.onEditListing != null) {
      await widget.onEditListing!(item);
      if (mounted && widget.onLoadListings != null) {
        await _loadListings();
      }
      return;
    }

    final result = await Navigator.of(context).push<ListingFormData>(
      MaterialPageRoute(
        builder: (_) => ListingFormScreen(
          initialData: item.toFormData(),
          onSubmit: widget.onSubmitListing,
          onSaveDraft: widget.onSaveDraft,
          onPickCodLocation: _openCodPicker,
        ),
      ),
    );

    if (result != null && mounted) {
      await _loadListings();
    }
  }

  Future<void> _handleMarkAsSold(MyListingItem item) async {
    if (_processingId != null) return;

    setState(() => _processingId = item.id);
    try {
      if (widget.onMarkAsSold != null) {
        await widget.onMarkAsSold!(item.id);
      } else {
        await context.read<ListingProvider>().markAsSold(item.id);
      }
      if (!mounted) return;
      setState(() {
        final index = _listings.indexWhere((e) => e.id == item.id);
        if (index != -1) {
          _listings[index] =
              _listings[index].copyWith(status: MyListingItem.statusSold);
        }
      });
      _showSnackBar('Iklan ditandai sebagai terjual.');
    } catch (_) {
      _showSnackBar(
        'Gagal menandai iklan terjual. Silakan coba lagi.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _processingId = null);
      }
    }
  }

  Future<void> _handleDeleteListing(MyListingItem item) async {
    if (_processingId != null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: _MyListingColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          title: const Text(
            'Hapus iklan?',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: _MyListingColors.textPrimary,
            ),
          ),
          content: Text(
            'Iklan "${item.title}" akan dihapus permanen dan tidak bisa dikembalikan.',
            style: const TextStyle(
              fontSize: 14,
              color: _MyListingColors.textSecondary,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text(
                'Batal',
                style: TextStyle(color: _MyListingColors.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text(
                'Hapus',
                style: TextStyle(
                  color: _MyListingColors.error,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => _processingId = item.id);
    try {
      if (widget.onDeleteListing != null) {
        await widget.onDeleteListing!(item.id);
      } else {
        await context.read<ListingProvider>().deleteListing(item.id);
      }
      if (!mounted) return;
      setState(() {
        _listings.removeWhere((e) => e.id == item.id);
      });
      _showSnackBar('Iklan berhasil dihapus.');
    } catch (_) {
      _showSnackBar(
        'Gagal menghapus iklan. Silakan coba lagi.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _processingId = null);
      }
    }
  }

  Widget _buildHeader(int activeCount, int soldCount) {
    return Container(
      color: _MyListingColors.surface,
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 12, 20, 8),
              child: Row(
                children: [
                  if (Navigator.of(context).canPop())
                    IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      tooltip: 'Kembali',
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: _MyListingColors.textPrimary,
                      ),
                    )
                  else
                    const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Iklan saya',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: _MyListingColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            TabBar(
              controller: _tabController,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              labelPadding: const EdgeInsets.symmetric(horizontal: 12),
              labelColor: _MyListingColors.primary,
              unselectedLabelColor: _MyListingColors.textSecondary,
              labelStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              indicatorColor: _MyListingColors.primary,
              indicatorWeight: 2.5,
              dividerColor: _MyListingColors.border,
              tabs: [
                Tab(text: 'Aktif ($activeCount)'),
                Tab(text: 'Terjual ($soldCount)'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThumbnail(MyListingItem item) {
    final imageUrl = item.imageUrls.isNotEmpty ? item.imageUrls.first : null;
    if (imageUrl == null || imageUrl.isEmpty) {
      return Container(
        width: 76,
        height: 76,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: _MyListingColors.placeholderBg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Text(
          'Foto',
          style: TextStyle(
            fontSize: 12,
            color: _MyListingColors.textSecondary,
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.network(
        imageUrl,
        width: 76,
        height: 76,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(
          width: 76,
          height: 76,
          alignment: Alignment.center,
          color: _MyListingColors.placeholderBg,
          child: const Text(
            'Foto',
            style: TextStyle(
              fontSize: 12,
              color: _MyListingColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildListingCard(MyListingItem item) {
    final isProcessing = _processingId == item.id;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _MyListingColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _MyListingColors.border),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildThumbnail(item),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: _MyListingColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatRupiah(item.price),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: _MyListingColors.primary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${item.viewsCount} orang melihat · ${item.chatsCount} chat masuk',
                      style: const TextStyle(
                        fontSize: 12,
                        color: _MyListingColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (!item.isSold)
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 38,
                    child: OutlinedButton(
                      onPressed: isProcessing
                          ? null
                          : () => _handleEditListing(item),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _MyListingColors.textPrimary,
                        minimumSize: const Size(0, 38),
                        side: const BorderSide(
                          color: _MyListingColors.buttonBorder,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      child: const Text(
                        'Edit',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: SizedBox(
                    height: 38,
                    child: ElevatedButton(
                      onPressed: isProcessing
                          ? null
                          : () => _handleMarkAsSold(item),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _MyListingColors.primary,
                        foregroundColor: _MyListingColors.surface,
                        minimumSize: const Size(0, 38),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      child: isProcessing
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: _MyListingColors.surface,
                              ),
                            )
                          : const Text(
                              'Tandai terjual',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 38,
                  child: OutlinedButton(
                    onPressed: isProcessing
                        ? null
                        : () => _handleDeleteListing(item),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _MyListingColors.error,
                      minimumSize: const Size(0, 38),
                      side: BorderSide(
                        color: _MyListingColors.error.withValues(alpha: 0.35),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                    child: const Text(
                      'Hapus',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            )
          else
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _MyListingColors.lightTeal,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Terjual',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _MyListingColors.primary,
                    ),
                  ),
                ),
                const Spacer(),
                SizedBox(
                  height: 36,
                  child: OutlinedButton(
                    onPressed: isProcessing
                        ? null
                        : () => _handleDeleteListing(item),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _MyListingColors.error,
                      minimumSize: const Size(0, 38),
                      side: BorderSide(
                        color: _MyListingColors.error.withValues(alpha: 0.35),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                    child: const Text(
                      'Hapus',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildListBody(List<MyListingItem> items, {required bool isSoldTab}) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: _MyListingColors.primary),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.wifi_off_rounded,
                size: 48,
                color: _MyListingColors.textSecondary,
              ),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: _MyListingColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadListings,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _MyListingColors.primary,
                  foregroundColor: _MyListingColors.surface,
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

    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isSoldTab
                    ? Icons.inventory_2_outlined
                    : Icons.storefront_outlined,
                size: 48,
                color: _MyListingColors.textSecondary,
              ),
              const SizedBox(height: 12),
              Text(
                isSoldTab
                    ? 'Belum ada iklan terjual'
                    : 'Belum ada iklan aktif',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _MyListingColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isSoldTab
                    ? 'Iklan yang kamu tandai terjual akan muncul di sini.'
                    : 'Mulai jual barang bekasmu ke mahasiswa lain di kampus.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: _MyListingColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final listView = ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      itemCount: items.length,
      itemBuilder: (context, index) => _buildListingCard(items[index]),
    );

    return RefreshIndicator(
      color: _MyListingColors.primary,
      onRefresh: _loadListings,
      child: listView,
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeItems = _activeListings;
    final soldItems = _soldListings;

    return Scaffold(
      backgroundColor: _MyListingColors.background,
      body: Column(
        children: [
          _buildHeader(activeItems.length, soldItems.length),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildListBody(activeItems, isSoldTab: false),
                _buildListBody(soldItems, isSoldTab: true),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _handleCreateListing,
        backgroundColor: _MyListingColors.accent,
        foregroundColor: _MyListingColors.surface,
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
        icon: const Icon(Icons.add),
        label: const Text(
          'Pasang iklan',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
