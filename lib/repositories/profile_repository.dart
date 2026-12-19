import 'dart:typed_data';

import 'package:harmoni_market/models/profile_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileRepository {
  final SupabaseClient _client;

  ProfileRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  String? get currentUserId => _client.auth.currentUser?.id;

  Future<ProfileModel> getCurrentProfile() async {
    final userId = currentUserId;
    if (userId == null) {
      throw Exception('Sesi login tidak ditemukan.');
    }

    final data = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .single();

    return ProfileModel.fromJson(data);
  }

  Future<ProfileModel> updateProfile({
    required String fullName,
    String? major,
    String? whatsappNumber,
    String? bio,
    String? avatarUrl,
  }) async {
    final userId = currentUserId;
    if (userId == null) {
      throw Exception('Sesi login tidak ditemukan.');
    }

    final payload = <String, dynamic>{
      'full_name': fullName.trim(),
      'major': major?.trim().isEmpty == true ? null : major?.trim(),
      'whatsapp_number':
          whatsappNumber?.trim().isEmpty == true ? null : whatsappNumber?.trim(),
      'bio': bio?.trim().isEmpty == true ? null : bio?.trim(),
    };

    if (avatarUrl != null) {
      payload['avatar_url'] = avatarUrl;
    }

    final updated = await _client
        .from('profiles')
        .update(payload)
        .eq('id', userId)
        .select()
        .single();

    return ProfileModel.fromJson(updated);
  }

  Future<String> uploadAvatar(Uint8List bytes, {String extension = 'jpg'}) async {
    final userId = currentUserId;
    if (userId == null) {
      throw Exception('Sesi login tidak ditemukan.');
    }

    final sanitizedExt = extension.toLowerCase().replaceAll('.', '');
    final fileExt = sanitizedExt.isEmpty ? 'jpg' : sanitizedExt;
    final path = '$userId.$fileExt';

    await _client.storage.from('avatars').uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            upsert: true,
            contentType: fileExt == 'png' ? 'image/png' : 'image/jpeg',
          ),
        );

    final publicUrl = _client.storage.from('avatars').getPublicUrl(path);
    return '$publicUrl?t=${DateTime.now().millisecondsSinceEpoch}';
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }
}
