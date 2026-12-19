import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/draft_listing_model.dart';
import '../../providers/draft_provider.dart';
import '../../providers/listing_provider.dart';
import '../../services/local_cache_service.dart';
import 'pick_cod_screen.dart';


class _ListingColors {
  static const Color primary = Color(0xFF0E6B64);
  static const Color accent = Color(0xFFF97316);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFF8FAFB);
  static const Color border = Color(0xFFE5E7EB);
  static const Color inputBorder = Color(0xFFD1D5DB);
  static const Color placeholderBg = Color(0xFFE5E7EB);
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color error = Color(0xFFDC2626);
  static const Color warningBg = Color(0xFFFEF3C7);
  static const Color warningText = Color(0xFF92400E);
  static const Color lightTeal = Color(0xFFE6F4F1);
}

class CodLocationData {
  const CodLocationData({
    required this.name,
    required this.lat,
    required this.lng,
  });

  final String name;
  final double lat;
  final double lng;

  CodLocationData copyWith({
    String? name,
    double? lat,
    double? lng,
  }) {
    return CodLocationData(
      name: name ?? this.name,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
    );
  }
}

class ListingFormData {
  const ListingFormData({
    this.id,
    required this.title,
    required this.price,
    required this.category,
    this.condition = 'Bekas baik',
    required this.description,
    this.existingImageUrls = const [],
    this.localImagePaths = const [],
    required this.codLocation,
    this.storageBucket = listingImagesBucket,
  });

  static const String listingImagesBucket = 'listing-images';

  final String? id;
  final String title;
  final int price;
  final String category;
  final String condition;
  final String description;
  final List<String> existingImageUrls;
  final List<String> localImagePaths;
  final CodLocationData codLocation;
  final String storageBucket;

  ListingFormData copyWith({
    String? id,
    String? title,
    int? price,
    String? category,
    String? condition,
    String? description,
    List<String>? existingImageUrls,
    List<String>? localImagePaths,
    CodLocationData? codLocation,
    String? storageBucket,
  }) {
    return ListingFormData(
      id: id ?? this.id,
      title: title ?? this.title,
      price: price ?? this.price,
      category: category ?? this.category,
      condition: condition ?? this.condition,
      description: description ?? this.description,
      existingImageUrls: existingImageUrls ?? this.existingImageUrls,
      localImagePaths: localImagePaths ?? this.localImagePaths,
      codLocation: codLocation ?? this.codLocation,
      storageBucket: storageBucket ?? this.storageBucket,
    );
  }
}

class _SelectedPhoto {
  const _SelectedPhoto({
    required this.path,
    required this.isRemote,
  });

  final String path;
  final bool isRemote;
}

class ListingFormScreen extends StatefulWidget {
  const ListingFormScreen({
    super.key,
    this.initialData,
    this.onSubmit,
    this.onSaveDraft,
    this.onPickCodLocation,
    this.connectivityChecker,
    this.categories = defaultCategories,
  });

  static const int maxPhotos = 3;
  static const String storageBucket = ListingFormData.listingImagesBucket;
  static const List<String> defaultCategories = [
    'Buku',
    'Elektronik',
    'Perabot kos',
    'Praktikum',
    'Lainnya',
  ];
  static const List<String> defaultConditions = [
    'Baru',
    'Seperti baru',
    'Bekas baik',
    'Bekas',
  ];
  static const CodLocationData defaultCodLocation = CodLocationData(
    name: 'Perpustakaan Undiksha',
    lat: -8.1161,
    lng: 115.0873,
  );

  final ListingFormData? initialData;
  final Future<void> Function(ListingFormData data)? onSubmit;
  final Future<void> Function(ListingFormData data)? onSaveDraft;
  final Future<CodLocationData?> Function(CodLocationData current)?
      onPickCodLocation;
  final Future<bool> Function()? connectivityChecker;
  final List<String> categories;

  bool get isEditMode => initialData != null;

  @override
  State<ListingFormScreen> createState() => _ListingFormScreenState();
}

class _ListingFormScreenState extends State<ListingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _imagePicker = ImagePicker();
  final _connectivity = Connectivity();

  late final TextEditingController _titleController;
  late final TextEditingController _priceController;
  late final TextEditingController _descriptionController;

  late String _selectedCategory;
  late String _selectedCondition;
  late CodLocationData _codLocation;
  final List<_SelectedPhoto> _photos = [];

  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  Timer? _autoSaveTimer;
  bool _isOffline = false;
  bool _isFromCache = false;
  bool _isSubmitting = false;
  bool _hasAttemptedSubmit = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialData;
    _titleController = TextEditingController(text: initial?.title ?? '');
    _priceController = TextEditingController(
      text: initial != null && initial.price > 0 ? '${initial.price}' : '',
    );
    _descriptionController =
        TextEditingController(text: initial?.description ?? '');

    final availableCategories = widget.categories.isNotEmpty
        ? widget.categories
        : ListingFormScreen.defaultCategories;
    if (initial != null && availableCategories.contains(initial.category)) {
      _selectedCategory = initial.category;
    } else {
      _selectedCategory = availableCategories.first;
    }

    if (initial != null &&
        ListingFormScreen.defaultConditions.contains(initial.condition)) {
      _selectedCondition = initial.condition;
    } else {
      _selectedCondition = 'Bekas baik';
    }

    _codLocation = initial?.codLocation ?? ListingFormScreen.defaultCodLocation;

    if (initial != null) {
      for (final url in initial.existingImageUrls) {
        if (_photos.length < ListingFormScreen.maxPhotos) {
          _photos.add(_SelectedPhoto(path: url, isRemote: true));
        }
      }
      for (final localPath in initial.localImagePaths) {
        if (_photos.length < ListingFormScreen.maxPhotos) {
          _photos.add(_SelectedPhoto(path: localPath, isRemote: false));
        }
      }
    }

    _initConnectivity();
    _titleController.addListener(_scheduleAutoSaveDraft);
    _priceController.addListener(_scheduleAutoSaveDraft);
    _descriptionController.addListener(_scheduleAutoSaveDraft);
    if (widget.initialData == null) {
      _restoreFormDraftFromCache();
    }
  }

  @override
  void dispose() {
    _autoSaveTimer?.cancel();
    _connectivitySubscription?.cancel();
    _titleController.removeListener(_scheduleAutoSaveDraft);
    _priceController.removeListener(_scheduleAutoSaveDraft);
    _descriptionController.removeListener(_scheduleAutoSaveDraft);
    _titleController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _restoreFormDraftFromCache() async {
    final cached = await LocalCacheService.instance.getFormDraft();
    if (cached == null || !mounted) {
      return;
    }
    final hasContent = cached.title.isNotEmpty ||
        cached.price > 0 ||
        cached.description.isNotEmpty ||
        cached.localImagePaths.isNotEmpty;
    if (!hasContent) {
      return;
    }

    final categories = widget.categories.isNotEmpty
        ? widget.categories
        : ListingFormScreen.defaultCategories;

    setState(() {
      _titleController.text = cached.title;
      _priceController.text = cached.price > 0 ? '${cached.price}' : '';
      _descriptionController.text = cached.description;
      if (categories.contains(cached.category)) {
        _selectedCategory = cached.category;
      }
      if (ListingFormScreen.defaultConditions.contains(cached.condition)) {
        _selectedCondition = cached.condition;
      }
      if (cached.codLocationName.isNotEmpty) {
        _codLocation = CodLocationData(
          name: cached.codLocationName,
          lat: cached.codLat,
          lng: cached.codLng,
        );
      }
      _photos
        ..clear()
        ..addAll(
          cached.localImagePaths
              .take(ListingFormScreen.maxPhotos)
              .map((path) => _SelectedPhoto(path: path, isRemote: false)),
        );
      _isFromCache = true;
    });
  }

  void _scheduleAutoSaveDraft() {
    final isDraftEdit = widget.initialData == null || widget.onSaveDraft != null;
    if (!isDraftEdit || _isSubmitting) {
      return;
    }
    _autoSaveTimer?.cancel();
    _autoSaveTimer = Timer(
      const Duration(milliseconds: 350),
      _persistFormDraftToCache,
    );
  }

  Future<void> _persistFormDraftToCache() async {
    if (!mounted) {
      return;
    }
    final formData = _buildFormData();
    final hasContent = formData.title.isNotEmpty ||
        formData.price > 0 ||
        formData.description.isNotEmpty ||
        formData.localImagePaths.isNotEmpty;

    if (!hasContent) {
      await LocalCacheService.instance.clearFormDraft();
      return;
    }

    final draft = DraftListingModel(
      localId: formData.id ?? 'active_form_draft',
      title: formData.title,
      price: formData.price,
      category: formData.category,
      condition: formData.condition,
      description: formData.description,
      localImagePaths: formData.localImagePaths,
      codLocationName: formData.codLocation.name,
      codLat: formData.codLocation.lat,
      codLng: formData.codLocation.lng,
      updatedAt: DateTime.now(),
    );

    if (widget.initialData == null) {
      await LocalCacheService.instance.saveFormDraft(draft);
    } else if (widget.onSaveDraft != null && formData.id != null) {
      try {
        await context.read<DraftProvider>().saveDraft(draft);
      } catch (_) {}
    }
  }

  Future<void> _initConnectivity() async {
    final online = await _checkIsOnline();
    if (!mounted) return;
    setState(() => _isOffline = !online);

    if (widget.connectivityChecker == null) {
      _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
        (results) {
          if (!mounted) return;
          setState(() => _isOffline = _isDisconnected(results));
        },
      );
    }
  }

  bool _isDisconnected(List<ConnectivityResult> results) {
    return results.isEmpty ||
        results.every((result) => result == ConnectivityResult.none);
  }

  Future<bool> _checkIsOnline() async {
    if (widget.connectivityChecker != null) {
      return widget.connectivityChecker!();
    }
    try {
      final results = await _connectivity.checkConnectivity();
      return !_isDisconnected(results);
    } catch (_) {
      return true;
    }
  }

  ListingFormData _buildFormData() {
    final existingUrls = _photos
        .where((photo) => photo.isRemote)
        .map((photo) => photo.path)
        .toList();
    final localPaths = _photos
        .where((photo) => !photo.isRemote)
        .map((photo) => photo.path)
        .toList();

    return ListingFormData(
      id: widget.initialData?.id,
      title: _titleController.text.trim(),
      price: int.tryParse(_priceController.text.trim()) ?? 0,
      category: _selectedCategory,
      condition: _selectedCondition,
      description: _descriptionController.text.trim(),
      existingImageUrls: existingUrls,
      localImagePaths: localPaths,
      codLocation: _codLocation,
    );
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? _ListingColors.error : _ListingColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _showImageSourceSheet() async {
    if (_isSubmitting) return;
    if (_photos.length >= ListingFormScreen.maxPhotos) {
      _showSnackBar(
        'Maksimal ${ListingFormScreen.maxPhotos} foto barang.',
        isError: true,
      );
      return;
    }

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: _ListingColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: _ListingColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Pilih sumber foto',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: _ListingColors.textPrimary,
                      ),
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(
                    Icons.camera_alt_outlined,
                    color: _ListingColors.primary,
                  ),
                  title: const Text('Ambil dari Kamera'),
                  onTap: () => Navigator.of(context).pop(ImageSource.camera),
                ),
                ListTile(
                  leading: const Icon(
                    Icons.photo_library_outlined,
                    color: _ListingColors.primary,
                  ),
                  title: const Text('Pilih dari Galeri'),
                  onTap: () => Navigator.of(context).pop(ImageSource.gallery),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (source != null) {
      await _pickImage(source);
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 80,
      );
      if (pickedFile == null || !mounted) return;
      if (_photos.length >= ListingFormScreen.maxPhotos) return;

      setState(() {
        _photos.add(_SelectedPhoto(path: pickedFile.path, isRemote: false));
      });
      _scheduleAutoSaveDraft();
    } on PlatformException {
      _showSnackBar(
        source == ImageSource.camera
            ? 'Izin kamera ditolak. Aktifkan izin di pengaturan perangkat.'
            : 'Izin galeri ditolak. Aktifkan izin di pengaturan perangkat.',
        isError: true,
      );
    } catch (_) {
      _showSnackBar('Gagal mengambil foto. Silakan coba lagi.', isError: true);
    }
  }

  void _removePhoto(int index) {
    if (_isSubmitting) return;
    setState(() {
      _photos.removeAt(index);
    });
    _scheduleAutoSaveDraft();
  }

  Future<void> _handlePickCodLocation() async {
    final result = widget.onPickCodLocation != null
        ? await widget.onPickCodLocation!(_codLocation)
        : await Navigator.of(context).push<CodLocationData>(
            MaterialPageRoute<CodLocationData>(
              builder: (_) => PickCodScreen(
                initialLocation: _codLocation,
              ),
            ),
          );

    if (result != null && mounted) {
      setState(() {
        _codLocation = result;
      });
      _scheduleAutoSaveDraft();
    }
  }


  Future<void> _handleSave() async {
    if (_isSubmitting) return;
    FocusScope.of(context).unfocus();

    setState(() {
      _hasAttemptedSubmit = true;
      _errorMessage = null;
    });

    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    final formData = _buildFormData();
    setState(() => _isSubmitting = true);

    try {
      final isOnline = await _checkIsOnline();
      if (!mounted) return;
      setState(() => _isOffline = !isOnline);

      if (!isOnline) {
        await _saveAsDraft(
          formData,
          message:
              'Kamu sedang offline. Iklan disimpan otomatis sebagai draft lokal.',
        );
        return;
      }

      if (widget.onSubmit != null) {
        await widget.onSubmit!(formData);
        await LocalCacheService.instance.clearFormDraft();
        if (!mounted) return;
        Navigator.of(context).pop(formData);
        return;
      }

      await context.read<ListingProvider>().createOrUpdateListing(
            listingId: formData.id,
            title: formData.title,
            price: formData.price,
            category: formData.category,
            condition: formData.condition,
            description: formData.description,
            existingImageUrls: formData.existingImageUrls,
            localImagePaths: formData.localImagePaths,
            codLocationName: formData.codLocation.name,
            codLat: formData.codLocation.lat,
            codLng: formData.codLocation.lng,
          );
      await LocalCacheService.instance.clearFormDraft();
      if (!mounted) return;
      _showSnackBar(
        widget.isEditMode
            ? 'Perubahan iklan berhasil disimpan.'
            : 'Iklan berhasil dipasang.',
      );
      Navigator.of(context).pop(formData);
    } on SocketException {
      if (!mounted) return;
      setState(() => _isOffline = true);
      await _saveAsDraft(
        formData,
        message: 'Koneksi terputus. Iklan disimpan sebagai draft lokal.',
      );
    } on StorageException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal mengunggah foto: ${e.message}';
      });
    } on PostgrestException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal menyimpan data iklan: ${e.message}';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal menyimpan iklan: $e';
      });
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _saveAsDraft(
    ListingFormData formData, {
    required String message,
  }) async {
    if (widget.onSaveDraft != null) {
      try {
        await widget.onSaveDraft!(formData);
        await LocalCacheService.instance.clearFormDraft();
        if (!mounted) return;
        _showSnackBar(message);
        Navigator.of(context).pop(formData);
      } catch (_) {
        if (!mounted) return;
        setState(() {
          _errorMessage = 'Gagal menyimpan draft lokal. Silakan coba lagi.';
        });
      }
      return;
    }

    try {
      final draft = DraftListingModel(
        localId: formData.id ?? 'draft_${DateTime.now().microsecondsSinceEpoch}',
        title: formData.title,
        price: formData.price,
        category: formData.category,
        condition: formData.condition,
        description: formData.description,
        localImagePaths: formData.localImagePaths,
        codLocationName: formData.codLocation.name,
        codLat: formData.codLocation.lat,
        codLng: formData.codLocation.lng,
        updatedAt: DateTime.now(),
      );
      await context.read<DraftProvider>().saveDraft(draft);
      await LocalCacheService.instance.clearFormDraft();
      if (!mounted) return;
      _showSnackBar(message);
      Navigator.of(context).pop(formData);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal menyimpan draft lokal. Silakan coba lagi.';
      });
    }
  }

  String? _validateTitle(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.length < 5) {
      return 'Judul wajib diisi (minimal 5 karakter)';
    }
    return null;
  }

  String? _validatePrice(String? value) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) {
      return 'Harga wajib diisi';
    }
    final parsed = int.tryParse(raw);
    if (parsed == null || parsed <= 0) {
      return 'Harga harus lebih dari 0';
    }
    return null;
  }

  String? _validateDescription(String? value) {
    if ((value?.trim() ?? '').isEmpty) {
      return 'Deskripsi wajib diisi';
    }
    return null;
  }

  InputDecoration _buildInputDecoration({
    required String hintText,
    EdgeInsetsGeometry contentPadding = const EdgeInsets.symmetric(
      horizontal: 14,
      vertical: 14,
    ),
  }) {
    OutlineInputBorder borderWith(Color color, {double width = 1}) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(
        color: _ListingColors.textSecondary,
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ),
      filled: true,
      fillColor: _ListingColors.surface,
      contentPadding: contentPadding,
      border: borderWith(_ListingColors.inputBorder),
      enabledBorder: borderWith(_ListingColors.inputBorder),
      focusedBorder: borderWith(_ListingColors.primary, width: 1.5),
      errorBorder: borderWith(_ListingColors.error),
      focusedErrorBorder: borderWith(_ListingColors.error, width: 1.5),
      errorStyle: const TextStyle(
        color: _ListingColors.error,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: _ListingColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      decoration: const BoxDecoration(
        color: _ListingColors.surface,
        border: Border(
          bottom: BorderSide(color: _ListingColors.border),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 56,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                TextButton(
                  onPressed: _isSubmitting
                      ? null
                      : () => Navigator.of(context).maybePop(),
                  child: const Text(
                    'Batal',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: _ListingColors.textSecondary,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    widget.isEditMode ? 'Edit iklan' : 'Pasang iklan',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: _ListingColors.textPrimary,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _isSubmitting ? null : _handleSave,
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: _ListingColors.primary,
                          ),
                        )
                      : const Text(
                          'Simpan',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: _ListingColors.primary,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOfflineBanner() {
    final text = _isFromCache
        ? 'Mode Offline - Menampilkan data tersimpan. Iklan akan disimpan sebagai draft lokal.'
        : 'Kamu sedang offline. Iklan akan disimpan sebagai draft lokal.';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: _ListingColors.warningBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: _ListingColors.warningText.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.wifi_off_rounded,
            size: 18,
            color: _ListingColors.warningText,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: _ListingColors.warningText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBanner(String message) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: _ListingColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: _ListingColors.error.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 18,
            color: _ListingColors.error,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: _ListingColors.error,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoSection() {
    final canAddMore = _photos.length < ListingFormScreen.maxPhotos;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Foto barang (maks. ${ListingFormScreen.maxPhotos})'),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            if (_photos.isEmpty) _buildEmptyPhotoSlot(),
            for (var i = 0; i < _photos.length; i++) _buildPhotoThumbnail(i),
            if (canAddMore) _buildAddPhotoButton(),
          ],
        ),
      ],
    );
  }

  Widget _buildEmptyPhotoSlot() {
    return Container(
      width: 92,
      height: 92,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: _ListingColors.placeholderBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text(
        'Foto 1',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: _ListingColors.textSecondary,
        ),
      ),
    );
  }

  Widget _buildPhotoThumbnail(int index) {
    final photo = _photos[index];

    Widget imageWidget;
    if (photo.isRemote || kIsWeb) {
      imageWidget = Image.network(
        photo.path,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const ColoredBox(
          color: _ListingColors.background,
          child: Icon(
            Icons.broken_image_outlined,
            color: _ListingColors.textSecondary,
          ),
        ),
      );
    } else {
      imageWidget = Image.file(
        File(photo.path),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const ColoredBox(
          color: _ListingColors.background,
          child: Icon(
            Icons.broken_image_outlined,
            color: _ListingColors.textSecondary,
          ),
        ),
      );
    }

    return SizedBox(
      width: 92,
      height: 92,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: _ListingColors.border),
                borderRadius: BorderRadius.circular(12),
              ),
              child: imageWidget,
            ),
          ),
          if (index == 0)
            Positioned(
              left: 6,
              bottom: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: _ListingColors.lightTeal,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'Utama',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: _ListingColors.primary,
                  ),
                ),
              ),
            ),
          Positioned(
            top: 4,
            right: 4,
            child: GestureDetector(
              onTap: () => _removePhoto(index),
              child: Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(
                  color: _ListingColors.accent,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close,
                  size: 14,
                  color: _ListingColors.surface,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddPhotoButton() {
    return InkWell(
      onTap: _showImageSourceSheet,
      borderRadius: BorderRadius.circular(12),
      child: CustomPaint(
        painter: const _DashedBorderPainter(
          color: _ListingColors.primary,
          radius: 12,
        ),
        child: const SizedBox(
          width: 92,
          height: 92,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add,
                size: 24,
                color: _ListingColors.primary,
              ),
              SizedBox(height: 4),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  'Kamera / Galeri',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: _ListingColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCodSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Titik COD'),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: _ListingColors.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _ListingColors.inputBorder),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _codLocation.name,
                  style: const TextStyle(
                    fontSize: 14,
                    color: _ListingColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: _handlePickCodLocation,
                borderRadius: BorderRadius.circular(6),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Text(
                    'Ubah di peta',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: _ListingColors.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = widget.categories.isNotEmpty
        ? widget.categories
        : ListingFormScreen.defaultCategories;

    return Scaffold(
      backgroundColor: _ListingColors.surface,
      body: Column(
        children: [
          _buildAppBar(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: Form(
                key: _formKey,
                autovalidateMode: _hasAttemptedSubmit
                    ? AutovalidateMode.onUserInteraction
                    : AutovalidateMode.disabled,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_isOffline) _buildOfflineBanner(),
                    if (_errorMessage != null) _buildErrorBanner(_errorMessage!),
                    _buildPhotoSection(),
                    const SizedBox(height: 20),
                    _buildLabel('Judul iklan'),
                    TextFormField(
                      controller: _titleController,
                      enabled: !_isSubmitting,
                      textInputAction: TextInputAction.next,
                      validator: _validateTitle,
                      decoration: _buildInputDecoration(
                        hintText: 'Contoh: Buku Kalkulus Edisi 8',
                      ),
                    ),
                    const SizedBox(height: 18),
                    _buildLabel('Harga (Rp)'),
                    TextFormField(
                      controller: _priceController,
                      enabled: !_isSubmitting,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: _validatePrice,
                      decoration: _buildInputDecoration(hintText: '0'),
                    ),
                    const SizedBox(height: 18),
                    _buildLabel('Kategori'),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedCategory,
                      icon: const Icon(
                        Icons.arrow_drop_down_rounded,
                        color: _ListingColors.textSecondary,
                      ),
                      decoration: _buildInputDecoration(hintText: ''),
                      items: categories
                          .map(
                            (category) => DropdownMenuItem<String>(
                              value: category,
                              child: Text(
                                category,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: _ListingColors.textPrimary,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: _isSubmitting
                          ? null
                          : (value) {
                              if (value != null) {
                                setState(() => _selectedCategory = value);
                                _scheduleAutoSaveDraft();
                              }
                            },
                    ),
                    const SizedBox(height: 18),
                    _buildLabel('Kondisi'),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedCondition,
                      icon: const Icon(
                        Icons.arrow_drop_down_rounded,
                        color: _ListingColors.textSecondary,
                      ),
                      decoration: _buildInputDecoration(hintText: ''),
                      items: ListingFormScreen.defaultConditions
                          .map(
                            (condition) => DropdownMenuItem<String>(
                              value: condition,
                              child: Text(
                                condition,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: _ListingColors.textPrimary,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: _isSubmitting
                          ? null
                          : (value) {
                              if (value != null) {
                                setState(() => _selectedCondition = value);
                                _scheduleAutoSaveDraft();
                              }
                            },
                    ),
                    const SizedBox(height: 18),
                    _buildLabel('Deskripsi'),
                    TextFormField(
                      controller: _descriptionController,
                      enabled: !_isSubmitting,
                      minLines: 4,
                      maxLines: 6,
                      textInputAction: TextInputAction.newline,
                      validator: _validateDescription,
                      decoration: _buildInputDecoration(
                        hintText: 'Kondisi, kelengkapan, alasan dijual...',
                        contentPadding: const EdgeInsets.all(14),
                      ),
                    ),
                    const SizedBox(height: 18),
                    _buildCodSection(),
                    const SizedBox(height: 12),
                    const Text(
                      'Draf disimpan otomatis jika koneksi terputus.',
                      style: TextStyle(
                        fontSize: 12,
                        color: _ListingColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({
    required this.color,
    required this.radius,
  });

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);

    const dashWidth = 5.0;
    const dashSpace = 4.0;

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.radius != radius;
  }
}
