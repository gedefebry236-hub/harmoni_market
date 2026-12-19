import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:harmoni_market/models/profile_model.dart';
import 'package:harmoni_market/repositories/profile_repository.dart';

class ProfileProvider extends ChangeNotifier {
  final ProfileRepository _repository;

  ProfileProvider({ProfileRepository? repository})
      : _repository = repository ?? ProfileRepository();

  ProfileModel? _profile;
  bool _isLoading = false;
  bool _isSaving = false;
  bool _isUploadingAvatar = false;
  String? _errorMessage;

  ProfileModel? get profile => _profile;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get isUploadingAvatar => _isUploadingAvatar;
  String? get errorMessage => _errorMessage;

  Future<void> fetchProfile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _profile = await _repository.getCurrentProfile();
    } catch (_) {
      _errorMessage = 'Gagal memuat profil. Periksa koneksi internet Anda.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateProfile({
    required String fullName,
    String? major,
    String? whatsappNumber,
    String? bio,
    Uint8List? avatarBytes,
    String avatarExtension = 'jpg',
  }) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      String? uploadedAvatarUrl;
      if (avatarBytes != null) {
        _isUploadingAvatar = true;
        notifyListeners();
        uploadedAvatarUrl = await _repository.uploadAvatar(
          avatarBytes,
          extension: avatarExtension,
        );
        _isUploadingAvatar = false;
      }

      _profile = await _repository.updateProfile(
        fullName: fullName,
        major: major,
        whatsappNumber: whatsappNumber,
        bio: bio,
        avatarUrl: uploadedAvatarUrl,
      );
      return true;
    } catch (_) {
      _errorMessage = 'Gagal menyimpan perubahan profil. Coba lagi.';
      return false;
    } finally {
      _isUploadingAvatar = false;
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> signOut() async {
    try {
      await _repository.signOut();
      _profile = null;
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (_) {
      _errorMessage = 'Gagal keluar dari akun. Coba lagi.';
      notifyListeners();
      return false;
    }
  }
}
