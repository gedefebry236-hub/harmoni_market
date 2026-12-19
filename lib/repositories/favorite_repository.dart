import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/favorite_model.dart';

class FavoriteRepository {
  static const String _selectQuery =
      'id, user_id, listing_id, created_at, listings(*, profiles(full_name))';

  final SupabaseClient? _injectedClient;

  FavoriteRepository({SupabaseClient? client}) : _injectedClient = client;

  SupabaseClient get _client => _injectedClient ?? Supabase.instance.client;

  String? get currentUserId => _client.auth.currentUser?.id;

  Future<List<FavoriteModel>> fetchFavorites(String userId) async {
    final response = await _client
        .from('favorites')
        .select(_selectQuery)
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (response as List<dynamic>)
        .map(
          (row) => FavoriteModel.fromJson(
            Map<String, dynamic>.from(row as Map),
          ),
        )
        .toList();
  }

  Future<FavoriteModel> addFavorite({
    required String userId,
    required String listingId,
  }) async {
    final response = await _client
        .from('favorites')
        .upsert(
          {
            'user_id': userId,
            'listing_id': listingId,
          },
          onConflict: 'user_id,listing_id',
        )
        .select(_selectQuery)
        .single();

    return FavoriteModel.fromJson(Map<String, dynamic>.from(response));
  }

  Future<void> removeFavorite({
    required String userId,
    required String listingId,
  }) async {
    await _client
        .from('favorites')
        .delete()
        .eq('user_id', userId)
        .eq('listing_id', listingId);
  }
}
