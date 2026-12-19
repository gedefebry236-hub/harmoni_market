import 'package:flutter/foundation.dart';

import '../models/draft_listing_model.dart';
import '../models/listing_model.dart';
import '../repositories/listing_repository.dart';

class SellerProfileData {
  final String id;
  final String fullName;
  final String major;
  final String bio;
  final String? avatarUrl;
  final DateTime? createdAt;
  final List<ListingModel> activeListings;
  final int soldCount;

  const SellerProfileData({
    required this.id,
    required this.fullName,
    required this.major,
    required this.bio,
    this.avatarUrl,
    this.createdAt,
    required this.activeListings,
    required this.soldCount,
  });
}

class ListingProvider extends ChangeNotifier {
  static const List<String> categories = [
    'Semua',
    'Buku',
    'Elektronik',
    'Perabot kos',
    'Praktikum',
    'Lainnya',
  ];

  final ListingRepository _repository;

  List<ListingModel> _allActiveListings = [];
  List<ListingModel> _filteredListings = [];
  List<ListingModel> _myListings = [];
  Map<String, int> _myListingChatCounts = {};
  String _selectedCategory = 'Semua';
  String _searchQuery = '';
  bool _isLoading = false;
  bool _isOfflineCache = false;
  String? _errorMessage;
  bool _disposed = false;

  ListingProvider({ListingRepository? repository})
      : _repository = repository ?? ListingRepository();

  List<ListingModel> get listings => List.unmodifiable(_filteredListings);
  List<ListingModel> get myListings => List.unmodifiable(_myListings);
  int get myActiveListingsCount =>
      _myListings.where((item) => !item.isSold).length;
  Map<String, int> get myListingChatCounts =>
      Map.unmodifiable(_myListingChatCounts);
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  bool get isOfflineCache => _isOfflineCache;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;
  bool get isEmpty => !_isLoading && !hasError && _filteredListings.isEmpty;
  bool get hasActiveFilters =>
      _selectedCategory != 'Semua' || _searchQuery.trim().isNotEmpty;

  Future<void> loadListings({bool forceRefresh = false}) async {
    if (_isLoading && !forceRefresh) {
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    _notify();

    try {
      final fetched = await _repository.fetchActiveListings();
      _allActiveListings = fetched.where((item) => !item.isSold).toList();
      _isOfflineCache = false;
      _applyFilters();
      try {
        await _repository.cacheListings(_allActiveListings);
      } catch (_) {}
    } catch (_) {
      final cached = await _repository.getCachedListings();
      if (cached.isNotEmpty) {
        _allActiveListings = cached.where((item) => !item.isSold).toList();
        _isOfflineCache = true;
        _errorMessage = null;
        _applyFilters();
      } else {
        _allActiveListings = [];
        _filteredListings = [];
        _isOfflineCache = false;
        _errorMessage =
            'Tidak dapat terhubung ke server. Periksa koneksi internetmu lalu coba lagi.';
      }
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  void setCategory(String category) {
    if (_selectedCategory == category) {
      return;
    }
    _selectedCategory = category;
    _applyFilters();
    _notify();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) {
      return;
    }
    _searchQuery = query;
    _applyFilters();
    _notify();
  }

  void clearFilters() {
    _selectedCategory = 'Semua';
    _searchQuery = '';
    _applyFilters();
    _notify();
  }

  Future<int?> incrementViewsCount(String listingId) async {
    final updatedCount = await _repository.incrementViewsCount(listingId);
    if (updatedCount == null) {
      return null;
    }

    final index = _allActiveListings.indexWhere((item) => item.id == listingId);
    if (index != -1) {
      _allActiveListings[index] = _allActiveListings[index].copyWith(
        viewsCount: updatedCount,
      );
      _applyFilters();
      _notify();
    }

    return updatedCount;
  }

  Future<Map<String, dynamic>?> fetchSellerSummary(String sellerId) {
    return _repository.fetchSellerSummary(sellerId);
  }

  Future<SellerProfileData> loadSellerProfileData(String sellerId) async {
    final results = await Future.wait([
      _repository.fetchSellerProfile(sellerId),
      _repository.fetchSellerActiveListings(sellerId),
      _repository.fetchSellerSoldCount(sellerId),
    ]);

    final profile = results[0] as Map<String, dynamic>?;
    final activeListings = results[1] as List<ListingModel>;
    final soldCount = results[2] as int;

    final fullName = (profile?['full_name'] ?? '').toString().trim();
    final major = (profile?['major'] ?? '').toString().trim();
    final bio = (profile?['bio'] ?? '').toString().trim();
    final avatarRaw = (profile?['avatar_url'] ?? '').toString().trim();
    final createdRaw = profile?['created_at'];

    return SellerProfileData(
      id: sellerId,
      fullName: fullName.isEmpty ? 'Penjual Kampus' : fullName,
      major: major.isEmpty ? 'Mahasiswa Undiksha' : major,
      bio: bio,
      avatarUrl: avatarRaw.isEmpty ? null : avatarRaw,
      createdAt: createdRaw is String ? DateTime.tryParse(createdRaw) : null,
      activeListings: activeListings,
      soldCount: soldCount,
    );
  }

  Future<ListingModel> createOrUpdateListing({
    String? listingId,
    required String title,
    required int price,
    required String category,
    required String condition,
    required String description,
    List<String> existingImageUrls = const [],
    List<String> localImagePaths = const [],
    required String codLocationName,
    required double codLat,
    required double codLng,
  }) async {
    final saved = listingId == null
        ? await _repository.createListing(
            title: title,
            price: price,
            category: category,
            condition: condition,
            description: description,
            existingImageUrls: existingImageUrls,
            localImagePaths: localImagePaths,
            codLocationName: codLocationName,
            codLat: codLat,
            codLng: codLng,
          )
        : await _repository.updateListing(
            listingId: listingId,
            title: title,
            price: price,
            category: category,
            condition: condition,
            description: description,
            existingImageUrls: existingImageUrls,
            localImagePaths: localImagePaths,
            codLocationName: codLocationName,
            codLat: codLat,
            codLng: codLng,
          );

    await loadListings(forceRefresh: true);
    await fetchMyListings();
    return saved;
  }

  Future<void> submitDraft(DraftListingModel draft) async {
    await createOrUpdateListing(
      title: draft.title,
      price: draft.price,
      category: draft.category,
      condition: draft.condition,
      description: draft.description,
      localImagePaths: draft.localImagePaths,
      codLocationName: draft.codLocationName,
      codLat: draft.codLat,
      codLng: draft.codLng,
    );
  }

  Future<List<ListingModel>> fetchMyListings() async {
    final items = await _repository.fetchMyListings();
    final ids = items.map((e) => e.id).toList();
    final chatCounts = await _repository.fetchListingChatCounts(ids);
    _myListings = items;
    _myListingChatCounts = chatCounts;
    _notify();
    return items;
  }

  Future<void> markAsSold(String listingId) async {
    await _repository.markListingAsSold(listingId);
    await loadListings(forceRefresh: true);
    await fetchMyListings();
  }

  Future<void> deleteListing(String listingId) async {
    await _repository.deleteListing(listingId);
    await loadListings(forceRefresh: true);
    await fetchMyListings();
  }

  Future<ListingModel?> fetchListingById(String listingId) {
    return _repository.fetchListingById(listingId);
  }

  void _applyFilters() {
    final normalizedQuery = _searchQuery.trim().toLowerCase();

    _filteredListings = _allActiveListings.where((item) {
      if (item.isSold) {
        return false;
      }

      final matchesCategory = _selectedCategory == 'Semua' ||
          item.category.toLowerCase() == _selectedCategory.toLowerCase();
      if (!matchesCategory) {
        return false;
      }

      if (normalizedQuery.isEmpty) {
        return true;
      }

      return item.title.toLowerCase().contains(normalizedQuery) ||
          item.category.toLowerCase().contains(normalizedQuery) ||
          item.condition.toLowerCase().contains(normalizedQuery) ||
          item.codLocationName.toLowerCase().contains(normalizedQuery);
    }).toList();
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
