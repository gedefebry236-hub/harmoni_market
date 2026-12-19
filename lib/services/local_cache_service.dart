import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/draft_listing_model.dart';
import '../models/profile_model.dart';

class LocalCacheService {
  static const String _profileKey = 'cached_user_profile_v1';
  static const String _draftsKey = 'cached_draft_listings_v1';
  static const String _formDraftKey = 'cached_listing_form_draft_v1';

  static final LocalCacheService instance = LocalCacheService();

  final SharedPreferences? _injectedPrefs;

  LocalCacheService({SharedPreferences? prefs}) : _injectedPrefs = prefs;

  Future<SharedPreferences> get _prefs async =>
      _injectedPrefs ?? await SharedPreferences.getInstance();

  Future<void> saveProfile(ProfileModel profile) async {
    final prefs = await _prefs;
    await prefs.setString(_profileKey, jsonEncode(profile.toJson()));
  }

  Future<ProfileModel?> getProfile() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_profileKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return null;
      }
      return ProfileModel.fromJson(Map<String, dynamic>.from(decoded));
    } catch (_) {
      return null;
    }
  }

  Future<void> clearProfile() async {
    final prefs = await _prefs;
    await prefs.remove(_profileKey);
  }

  Future<void> saveDrafts(List<DraftListingModel> drafts) async {
    final prefs = await _prefs;
    final encoded = drafts.map((draft) => draft.toJson()).toList();
    await prefs.setString(_draftsKey, jsonEncode(encoded));
  }

  Future<List<DraftListingModel>> getDrafts() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_draftsKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return [];
      }
      final drafts = decoded
          .whereType<Map>()
          .map(
            (item) => DraftListingModel.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList();
      drafts.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return drafts;
    } catch (_) {
      return [];
    }
  }

  Future<void> clearDrafts() async {
    final prefs = await _prefs;
    await prefs.remove(_draftsKey);
  }

  Future<void> saveFormDraft(DraftListingModel draft) async {
    final prefs = await _prefs;
    await prefs.setString(_formDraftKey, jsonEncode(draft.toJson()));
  }

  Future<DraftListingModel?> getFormDraft() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_formDraftKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return null;
      }
      return DraftListingModel.fromJson(Map<String, dynamic>.from(decoded));
    } catch (_) {
      return null;
    }
  }

  Future<void> clearFormDraft() async {
    final prefs = await _prefs;
    await prefs.remove(_formDraftKey);
  }
}
