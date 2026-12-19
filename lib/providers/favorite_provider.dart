import 'package:flutter/foundation.dart';

import '../models/favorite_model.dart';
import '../models/listing_model.dart';
import '../repositories/favorite_repository.dart';

class FavoriteProvider extends ChangeNotifier {
  final FavoriteRepository _repository;

  List<FavoriteModel> _favorites = [];
  final Set<String> _busyListingIds = {};
  bool _isLoading = false;
  String? _errorMessage;
  bool _disposed = false;

  FavoriteProvider({FavoriteRepository? repository})
      : _repository = repository ?? FavoriteRepository();

  List<FavoriteModel> get favorites => List.unmodifiable(_favorites);
  int get count => _favorites.length;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;
  bool get isEmpty => !_isLoading && !hasError && _favorites.isEmpty;

  bool isFavorite(String listingId) {
    return _favorites.any((item) => item.listingId == listingId);
  }

  bool isBusy(String listingId) => _busyListingIds.contains(listingId);

  String? _resolveUserId(String? userId) {
    if (userId != null && userId.trim().isNotEmpty) {
      return userId.trim();
    }
    try {
      return _repository.currentUserId;
    } catch (_) {
      return null;
    }
  }

  Future<void> loadFavorites({String? userId, bool forceRefresh = false}) async {
    if (_isLoading && !forceRefresh) {
      return;
    }

    final resolvedUserId = _resolveUserId(userId);
    if (resolvedUserId == null) {
      _favorites = [];
      _errorMessage = 'Silakan masuk terlebih dahulu untuk melihat favorit.';
      _isLoading = false;
      _notify();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    _notify();

    try {
      _favorites = await _repository.fetchFavorites(resolvedUserId);
      _errorMessage = null;
    } catch (_) {
      _errorMessage =
          'Tidak dapat memuat daftar favorit. Periksa koneksi internetmu lalu coba lagi.';
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  Future<bool> removeFavorite(String listingId, {String? userId}) async {
    final resolvedUserId = _resolveUserId(userId);
    if (resolvedUserId == null || _busyListingIds.contains(listingId)) {
      return false;
    }

    final index = _favorites.indexWhere((item) => item.listingId == listingId);
    if (index == -1) {
      return false;
    }

    final removedItem = _favorites[index];
    _busyListingIds.add(listingId);
    _favorites = List<FavoriteModel>.from(_favorites)..removeAt(index);
    _notify();

    try {
      await _repository.removeFavorite(
        userId: resolvedUserId,
        listingId: listingId,
      );
      return true;
    } catch (_) {
      final restored = List<FavoriteModel>.from(_favorites);
      restored.insert(index.clamp(0, restored.length), removedItem);
      _favorites = restored;
      _notify();
      return false;
    } finally {
      _busyListingIds.remove(listingId);
      _notify();
    }
  }

  Future<bool> toggleFavorite(ListingModel listing, {String? userId}) async {
    final resolvedUserId = _resolveUserId(userId);
    if (resolvedUserId == null) {
      throw StateError('Pengguna belum masuk.');
    }

    if (isFavorite(listing.id)) {
      final removed = await removeFavorite(
        listing.id,
        userId: resolvedUserId,
      );
      if (!removed) {
        throw StateError('Gagal menghapus favorit.');
      }
      return false;
    }

    _busyListingIds.add(listing.id);
    _notify();
    try {
      final added = await _repository.addFavorite(
        userId: resolvedUserId,
        listingId: listing.id,
      );
      final next = added.listing == null ? added.copyWith(listing: listing) : added;
      _favorites = [
        next,
        ..._favorites.where((item) => item.listingId != listing.id),
      ];
      _notify();
      return true;
    } finally {
      _busyListingIds.remove(listing.id);
      _notify();
    }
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
