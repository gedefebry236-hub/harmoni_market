import 'package:flutter/foundation.dart';

import '../models/listing_model.dart';
import '../repositories/listing_repository.dart';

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
  String _selectedCategory = 'Semua';
  String _searchQuery = '';
  bool _isLoading = false;
  bool _isOfflineCache = false;
  String? _errorMessage;
  bool _disposed = false;

  ListingProvider({ListingRepository? repository})
      : _repository = repository ?? ListingRepository();

  List<ListingModel> get listings => List.unmodifiable(_filteredListings);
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
