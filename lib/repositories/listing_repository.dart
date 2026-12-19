import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/listing_model.dart';

class ListingRepository {
  static const String _cacheKey = 'cached_active_listings_v1';

  final SupabaseClient? _injectedClient;
  final SharedPreferences? _injectedPrefs;

  ListingRepository({
    SupabaseClient? client,
    SharedPreferences? prefs,
  })  : _injectedClient = client,
        _injectedPrefs = prefs;

  SupabaseClient get _client => _injectedClient ?? Supabase.instance.client;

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
}
