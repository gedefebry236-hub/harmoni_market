import 'dart:convert';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/listing_model.dart';

class ListingRepository {
  static const String _cacheKey = 'cached_active_listings_v1';
  static const String listingImagesBucket = 'listing-images';

  final SupabaseClient? _injectedClient;
  final SharedPreferences? _injectedPrefs;

  ListingRepository({
    SupabaseClient? client,
    SharedPreferences? prefs,
  })  : _injectedClient = client,
        _injectedPrefs = prefs;

  SupabaseClient get _client => _injectedClient ?? Supabase.instance.client;

  String? get currentUserId => _client.auth.currentUser?.id;

  Future<SharedPreferences> get _prefs async =>
      _injectedPrefs ?? await SharedPreferences.getInstance();

  Future<List<ListingModel>> fetchActiveListings() async {
    final response = await _client
        .from('listings')
        .select()
        .eq('status', 'active')
        .order('created_at', ascending: false);

    return (response as List<dynamic>)
        .map((row) => ListingModel.fromJson(Map<String, dynamic>.from(row as Map)))
        .where((item) => !item.isSold)
        .toList();
  }

  Future<void> cacheListings(List<ListingModel> listings) async {
    final prefs = await _prefs;
    final activeItems = listings
        .where((item) => !item.isSold)
        .map((item) => item.toJson())
        .toList();
    await prefs.setString(_cacheKey, jsonEncode(activeItems));
  }

  Future<List<ListingModel>> getCachedListings() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_cacheKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return [];
      }
      return decoded
          .whereType<Map>()
          .map((item) => ListingModel.fromJson(Map<String, dynamic>.from(item)))
          .where((item) => !item.isSold)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<int?> incrementViewsCount(String listingId) async {
    try {
      final current = await _client
          .from('listings')
          .select('views_count')
          .eq('id', listingId)
          .maybeSingle();

      if (current == null) {
        return null;
      }

      final nextCount = ((current['views_count'] as num?)?.toInt() ?? 0) + 1;
      await _client
          .from('listings')
          .update({'views_count': nextCount})
          .eq('id', listingId);

      return nextCount;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> fetchSellerSummary(String sellerId) async {
    try {
      final row = await _client
          .from('profiles')
          .select('id, full_name, major, avatar_url')
          .eq('id', sellerId)
          .maybeSingle();

      if (row == null) {
        return null;
      }

      return Map<String, dynamic>.from(row);
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> fetchSellerProfile(String sellerId) async {
    final row = await _client
        .from('profiles')
        .select('id, full_name, major, bio, avatar_url, created_at')
        .eq('id', sellerId)
        .maybeSingle();

    if (row == null) {
      return null;
    }

    return Map<String, dynamic>.from(row);
  }

  Future<List<ListingModel>> fetchSellerActiveListings(String sellerId) async {
    final response = await _client
        .from('listings')
        .select()
        .eq('seller_id', sellerId)
        .eq('status', 'active')
        .order('created_at', ascending: false);

    return (response as List<dynamic>)
        .map((row) => ListingModel.fromJson(Map<String, dynamic>.from(row as Map)))
        .where((item) => !item.isSold)
        .toList();
  }

  Future<int> fetchSellerSoldCount(String sellerId) async {
    try {
      final response = await _client
          .from('listings')
          .select('id')
          .eq('seller_id', sellerId)
          .eq('status', 'sold');

      return (response as List<dynamic>).length;
    } catch (_) {
      return 0;
    }
  }

  Future<String> uploadListingImage(String filePath) async {
    final userId = currentUserId;
    if (userId == null) {
      throw Exception('Sesi login tidak ditemukan.');
    }

    final bytes = await XFile(filePath).readAsBytes();
    final ext = p.extension(filePath).toLowerCase().replaceAll('.', '');
    final fileExt = ext == 'png' ? 'png' : 'jpg';
    final storagePath =
        '$userId/${DateTime.now().microsecondsSinceEpoch}.$fileExt';

    await _client.storage.from(listingImagesBucket).uploadBinary(
          storagePath,
          bytes,
          fileOptions: FileOptions(
            upsert: false,
            contentType: fileExt == 'png' ? 'image/png' : 'image/jpeg',
          ),
        );

    return _client.storage.from(listingImagesBucket).getPublicUrl(storagePath);
  }

  Future<ListingModel> createListing({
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
    final userId = currentUserId;
    if (userId == null) {
      throw Exception('Sesi login tidak ditemukan.');
    }

    final uploadedUrls = <String>[];
    for (final path in localImagePaths) {
      final url = await uploadListingImage(path);
      uploadedUrls.add(url);
    }

    final imageUrls = [...existingImageUrls, ...uploadedUrls].take(3).toList();

    final inserted = await _client
        .from('listings')
        .insert({
          'seller_id': userId,
          'title': title.trim(),
          'price': price,
          'category': category,
          'condition': condition,
          'description': description.trim(),
          'image_urls': imageUrls,
          'cod_location_name': codLocationName.trim(),
          'cod_lat': codLat,
          'cod_lng': codLng,
          'status': 'active',
        })
        .select()
        .single();

    return ListingModel.fromJson(Map<String, dynamic>.from(inserted));
  }

  Future<ListingModel> updateListing({
    required String listingId,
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
    final userId = currentUserId;
    if (userId == null) {
      throw Exception('Sesi login tidak ditemukan.');
    }

    final uploadedUrls = <String>[];
    for (final path in localImagePaths) {
      final url = await uploadListingImage(path);
      uploadedUrls.add(url);
    }

    final imageUrls = [...existingImageUrls, ...uploadedUrls].take(3).toList();

    final updated = await _client
        .from('listings')
        .update({
          'title': title.trim(),
          'price': price,
          'category': category,
          'condition': condition,
          'description': description.trim(),
          'image_urls': imageUrls,
          'cod_location_name': codLocationName.trim(),
          'cod_lat': codLat,
          'cod_lng': codLng,
        })
        .eq('id', listingId)
        .eq('seller_id', userId)
        .select()
        .single();

    return ListingModel.fromJson(Map<String, dynamic>.from(updated));
  }

  Future<List<ListingModel>> fetchMyListings() async {
    final userId = currentUserId;
    if (userId == null) {
      return [];
    }

    final response = await _client
        .from('listings')
        .select()
        .eq('seller_id', userId)
        .order('created_at', ascending: false);

    return (response as List<dynamic>)
        .map((row) => ListingModel.fromJson(Map<String, dynamic>.from(row as Map)))
        .toList();
  }

  Future<Map<String, int>> fetchListingChatCounts(List<String> listingIds) async {
    if (listingIds.isEmpty) {
      return {};
    }

    try {
      final response = await _client
          .from('conversations')
          .select('listing_id')
          .inFilter('listing_id', listingIds);

      final counts = <String, int>{};
      for (final row in response as List<dynamic>) {
        final listingId = (row as Map)['listing_id']?.toString();
        if (listingId != null && listingId.isNotEmpty) {
          counts[listingId] = (counts[listingId] ?? 0) + 1;
        }
      }
      return counts;
    } catch (_) {
      return {};
    }
  }

  Future<void> markListingAsSold(String listingId) async {
    final userId = currentUserId;
    if (userId == null) {
      throw Exception('Sesi login tidak ditemukan.');
    }

    await _client
        .from('listings')
        .update({'status': 'sold'})
        .eq('id', listingId)
        .eq('seller_id', userId);
  }

  Future<void> deleteListing(String listingId) async {
    final userId = currentUserId;
    if (userId == null) {
      throw Exception('Sesi login tidak ditemukan.');
    }

    await _client
        .from('listings')
        .delete()
        .eq('id', listingId)
        .eq('seller_id', userId);
  }

  Future<ListingModel?> fetchListingById(String listingId) async {
    final row = await _client
        .from('listings')
        .select()
        .eq('id', listingId)
        .maybeSingle();

    if (row == null) {
      return null;
    }

    return ListingModel.fromJson(Map<String, dynamic>.from(row));
  }
}
