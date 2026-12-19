import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:harmoni_market/models/profile_model.dart';
import 'package:harmoni_market/repositories/profile_repository.dart';
import 'package:harmoni_market/services/local_cache_service.dart';

class ProfileProvider extends ChangeNotifier {
  final ProfileRepository _repository;
  final LocalCacheService _cacheService;
  final Connectivity _connectivity;

  ProfileProvider({
    ProfileRepository? repository,
    LocalCacheService? cacheService,
    Connectivity? connectivity,
  })  : _repository = repository ?? ProfileRepository(),
        _cacheService = cacheService ?? LocalCacheService.instance,
        _connectivity = connectivity ?? Connectivity();

  ProfileModel? _profile;
  bool _isLoading = false;
  bool _isSaving = false;
  bool _isUploadingAvatar = false;
  bool _isFromCache = false;
  String? _errorMessage;

  ProfileModel? get profile => _profile;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get isUploadingAvatar => _isUploadingAvatar;
  bool get isFromCache => _isFromCache;
  String? get errorMessage => _errorMessage;

  Future<bool> _isDeviceOffline() async {
    try {
      final results = await _connectivity.checkConnectivity();
      return results.isEmpty ||
          results.every((result) => result == ConnectivityResult.none);
    } catch (_) {
      return false;
    }
  }

  Future<void> _loadFromCacheOrError() async {
    final cached = await _cacheService.getProfile();
    if (cached != null) {
      _profile = cached;
      _isFromCache = true;
      _errorMessage = null;
    } else {
      _isFromCache = false;
      _errorMessage = 'Gagal memuat profil. Periksa koneksi internet Anda.';
    }
  }

  Future<void> fetchProfile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final offline = await _isDeviceOffline();
      if (offline) {
        await _loadFromCacheOrError();
        return;
      }

      final remoteProfile = await _repository.getCurrentProfile();
      _profile = remoteProfile;
      _isFromCache = false;
      await _cacheService.saveProfile(remoteProfile);
    } catch (_) {
      await _loadFromCacheOrError();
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

      final updated = await _repository.updateProfile(
        fullName: fullName,
        major: major,
        whatsappNumber: whatsappNumber,
        bio: bio,
        avatarUrl: uploadedAvatarUrl,
      );
      _profile = updated;
      _isFromCache = false;
      await _cacheService.saveProfile(updated);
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
      await _cacheService.clearProfile();
      _profile = null;
      _isFromCache = false;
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
