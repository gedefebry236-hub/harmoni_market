import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/draft_listing_model.dart';
import '../../providers/draft_provider.dart';
import '../../providers/listing_provider.dart';
import 'listing_form_screen.dart';
import 'pick_cod_screen.dart';

class _DraftColors {
  static const Color primary = Color(0xFF0E6B64);
  static const Color accent = Color(0xFFF97316);
  static const Color background = Color(0xFFF8FAFB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE5E7EB);
  static const Color buttonBorder = Color(0xFFD1D5DB);
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color error = Color(0xFFDC2626);
  static const Color errorBg = Color(0xFFFEE2E2);
  static const Color warningBg = Color(0xFFFEF3C7);
  static const Color warningText = Color(0xFF92400E);
}

class OfflineDraftsScreen extends StatefulWidget {
  const OfflineDraftsScreen({
    super.key,
    this.provider,
    this.syncHandler,
  });

  final DraftProvider? provider;
  final DraftSyncHandler? syncHandler;

  @override
  State<OfflineDraftsScreen> createState() => _OfflineDraftsScreenState();
}

class _OfflineDraftsScreenState extends State<OfflineDraftsScreen> {
  late final DraftProvider _provider;
  late final bool _ownsProvider;

  static const List<String> _monthNames = [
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
    DraftProvider? contextProvider;
    if (widget.provider == null) {
      try {
        contextProvider = context.read<DraftProvider>();
      } catch (_) {
        contextProvider = null;
      }
    }
    _ownsProvider = widget.provider == null && contextProvider == null;
    _provider = widget.provider ??
        contextProvider ??
        DraftProvider(syncHandler: widget.syncHandler);
    if (widget.syncHandler != null && !_ownsProvider) {
      _provider.setSyncHandler(widget.syncHandler);
    } else if (widget.syncHandler == null) {
      try {
        final listingProvider = context.read<ListingProvider>();
        _provider.setSyncHandler(listingProvider.submitDraft);
      } catch (_) {}
    }
    _provider.initialize();
  }

  @override
  void dispose() {
    if (_ownsProvider) {
      _provider.dispose();
    }
    super.dispose();
  }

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

  String _formatDateTime(DateTime dateTime) {
    final month = _monthNames[dateTime.month - 1];
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '${dateTime.day} $month, $hour:$minute';
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor:
              isError ? _DraftColors.error : _DraftColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<CodLocationData?> _openCodPicker(CodLocationData current) {
    return Navigator.of(context).push<CodLocationData>(
      MaterialPageRoute(
        builder: (_) => PickCodScreen(initialLocation: current),
      ),
    );
  }

  Future<void> _handleEditDraft(DraftListingModel draft) async {
    final initialData = ListingFormData(
      id: draft.localId,
      title: draft.title,
      price: draft.price,
      category: draft.category,
      description: draft.description,
      localImagePaths: draft.localImagePaths,
      codLocation: CodLocationData(
        name: draft.codLocationName,
        lat: draft.codLat,
        lng: draft.codLng,
      ),
    );

    final updated = await Navigator.of(context).push<ListingFormData>(
      MaterialPageRoute(
        builder: (_) => ListingFormScreen(
          initialData: initialData,
          onPickCodLocation: _openCodPicker,
          onSaveDraft: (data) async {
            await _provider.saveDraft(
              draft.copyWith(
                title: data.title,
                price: data.price,
                category: data.category,
                description: data.description,
                localImagePaths: data.localImagePaths,
                codLocationName: data.codLocation.name,
                codLat: data.codLocation.lat,
                codLng: data.codLocation.lng,
                updatedAt: DateTime.now(),
              ),
            );
          },
          onSubmit: (data) async {
            final updatedDraft = draft.copyWith(
              title: data.title,
              price: data.price,
              category: data.category,
              description: data.description,
              localImagePaths: data.localImagePaths,
              codLocationName: data.codLocation.name,
              codLat: data.codLocation.lat,
              codLng: data.codLocation.lng,
              updatedAt: DateTime.now(),
            );
            await _provider.saveDraft(updatedDraft);
            await _provider.syncDraft(updatedDraft.localId);
          },
        ),
      ),
    );

    if (updated != null && mounted) {
      await _provider.loadDrafts();
    }
  }

  Future<void> _handleSyncDraft(DraftListingModel draft) async {
    final success = await _provider.syncDraft(draft.localId);
    if (!mounted) return;
    if (success) {
      _showSnackBar('Draft "${draft.title}" berhasil dikirim.');
    } else if (_provider.errorMessage != null) {
      _showSnackBar(_provider.errorMessage!, isError: true);
    }
  }

  Future<void> _handleDeleteDraft(DraftListingModel draft) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: _DraftColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          title: const Text(
            'Hapus draft?',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: _DraftColors.textPrimary,
            ),
          ),
          content: Text(
            'Draft "${draft.title}" akan dihapus dari perangkat ini.',
            style: const TextStyle(
              fontSize: 14,
              color: _DraftColors.textSecondary,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text(
                'Batal',
                style: TextStyle(color: _DraftColors.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text(
                'Hapus draft',
                style: TextStyle(
                  color: _DraftColors.error,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;
    final deleted = await _provider.deleteDraft(draft.localId);
    if (!mounted) return;
    if (deleted) {
      _showSnackBar('Draft berhasil dihapus.');
    } else {
      _showSnackBar('Gagal menghapus draft.', isError: true);
    }
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
      decoration: const BoxDecoration(
        color: _DraftColors.surface,
        border: Border(
          bottom: BorderSide(color: _DraftColors.border),
        ),
      ),
      child: const SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Draft offline',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: _DraftColors.textPrimary,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Disimpan di HP. Akan dikirim saat online.',
              style: TextStyle(
                fontSize: 13,
                color: _DraftColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOfflineBanner(int draftCount) {
    final message = draftCount > 0
        ? 'Mode Offline - Menampilkan data tersimpan ($draftCount draft menunggu dikirim).'
        : 'Mode Offline - Menampilkan data tersimpan.';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: _DraftColors.warningBg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.wifi_off_rounded,
            size: 16,
            color: _DraftColors.warningText,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: _DraftColors.warningText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(DraftListingModel draft) {
    final isFailed = draft.isFailed;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isFailed ? _DraftColors.errorBg : _DraftColors.warningBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isFailed ? 'Gagal' : 'Menunggu',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: isFailed ? _DraftColors.error : _DraftColors.warningText,
        ),
      ),
    );
  }

  Widget _buildDraftCard(DraftListingModel draft) {
    final isSyncingThis = _provider.syncingDraftId == draft.localId;
    final isBusy = _provider.isSyncing;
    final isFailed = draft.isFailed;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _DraftColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _DraftColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  draft.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _DraftColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _buildStatusBadge(draft),
            ],
          ),
          const SizedBox(height: 8),
          if (isFailed)
            Text(
              draft.errorMessage ??
                  'Foto gagal diunggah. Coba lagi saat koneksi stabil.',
              style: const TextStyle(
                fontSize: 13,
                color: _DraftColors.error,
              ),
            )
          else
            Text(
              '${_formatRupiah(draft.price)} · Disimpan ${_formatDateTime(draft.updatedAt)}',
              style: const TextStyle(
                fontSize: 13,
                color: _DraftColors.textSecondary,
              ),
            ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: OutlinedButton(
                    onPressed: isBusy
                        ? null
                        : () => isFailed
                            ? _handleDeleteDraft(draft)
                            : _handleEditDraft(draft),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _DraftColors.textPrimary,
                      side: const BorderSide(color: _DraftColors.buttonBorder),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      isFailed ? 'Hapus draft' : 'Edit',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: ElevatedButton(
                    onPressed: isBusy ? null : () => _handleSyncDraft(draft),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _DraftColors.primary,
                      foregroundColor: _DraftColors.surface,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: isSyncingThis
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: _DraftColors.surface,
                            ),
                          )
                        : Text(
                            isFailed ? 'Coba lagi' : 'Kirim sekarang',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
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

  Widget _buildEmptyState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_done_outlined,
              size: 52,
              color: _DraftColors.accent,
            ),
            SizedBox(height: 12),
            Text(
              'Tidak ada draft offline',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _DraftColors.textPrimary,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Iklan yang disimpan saat koneksi terputus akan muncul di sini.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: _DraftColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: _DraftColors.error,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: _DraftColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _provider.loadDrafts,
              style: ElevatedButton.styleFrom(
                backgroundColor: _DraftColors.primary,
                foregroundColor: _DraftColors.surface,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _DraftColors.background,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: ListenableBuilder(
              listenable: _provider,
              builder: (context, _) {
                final drafts = _provider.drafts;

                if (_provider.isLoading && drafts.isEmpty) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: _DraftColors.primary,
                    ),
                  );
                }

                if (_provider.errorMessage != null && drafts.isEmpty) {
                  return _buildErrorState(_provider.errorMessage!);
                }

                if (drafts.isEmpty) {
                  return RefreshIndicator(
                    color: _DraftColors.primary,
                    onRefresh: _provider.loadDrafts,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        if (_provider.isOffline)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                            child: _buildOfflineBanner(0),
                          ),
                        const SizedBox(height: 120),
                        _buildEmptyState(),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  color: _DraftColors.primary,
                  onRefresh: _provider.loadDrafts,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: drafts.length + (_provider.isOffline ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (_provider.isOffline && index == 0) {
                        return _buildOfflineBanner(drafts.length);
                      }
                      final draftIndex =
                          _provider.isOffline ? index - 1 : index;
                      return _buildDraftCard(drafts[draftIndex]);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
