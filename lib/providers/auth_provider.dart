import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/constants/campus_domains.dart';
import '../repositories/auth_repository.dart';
import '../services/local_cache_service.dart';
import '../services/notification_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({
    AuthRepository? authRepository,
    NotificationService? notificationService,
  })  : _authRepository = authRepository ?? AuthRepository(),
        _notificationService =
            notificationService ?? NotificationService.instance;

  final AuthRepository _authRepository;
  final NotificationService _notificationService;

  bool _isLoading = false;
  User? _user;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  User? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null && _user!.emailConfirmedAt != null;

  void clearError() {
    if (_errorMessage == null) {
      return;
    }
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> checkAuthSession() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _user = await _authRepository.getVerifiedSessionUser();
      if (isAuthenticated) {
        unawaited(_notificationService.syncDeviceToken(_user!.id));
      }
      _isLoading = false;
      notifyListeners();
      return isAuthenticated;
    } catch (_) {
      _user = null;
      _errorMessage = 'Gagal memeriksa sesi login.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _authRepository.signInWithEmail(
        email: email,
        password: password,
      );
      if (user == null) {
        _errorMessage = 'Email atau password salah. Silakan periksa kembali.';
        _isLoading = false;
        notifyListeners();
        return false;
      }
      if (user.emailConfirmedAt == null) {
        _errorMessage =
            'Email belum diverifikasi. Cek kotak masuk email kampusmu.';
        _isLoading = false;
        notifyListeners();
        return false;
      }
      _user = user;
      unawaited(_notificationService.syncDeviceToken(user.id));
      _isLoading = false;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _errorMessage = _mapAuthError(e.message);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage =
          'Gagal masuk. Periksa koneksi internetmu dan coba lagi.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signUp({
    required String fullName,
    required String nim,
    required String email,
    required String password,
  }) async {
    if (!CampusDomains.isAllowedEmail(email)) {
      _errorMessage =
          'Gunakan email kampus (@undiksha.ac.id atau @student.undiksha.ac.id)';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _authRepository.signUpWithCampusEmail(
        fullName: fullName,
        nim: nim,
        email: email,
        password: password,
      );
      if (user == null) {
        _errorMessage = 'Pendaftaran gagal. Silakan coba lagi.';
        _isLoading = false;
        notifyListeners();
        return false;
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _errorMessage = _mapAuthError(e.message);
      _isLoading = false;
      notifyListeners();
      return false;
    } on PostgrestException catch (e) {
      _errorMessage = _mapDatabaseError(e.message);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage =
          'Gagal mendaftar. Periksa koneksi internetmu dan coba lagi.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> resendVerificationEmail(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authRepository.resendVerificationEmail(email);
      _isLoading = false;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _errorMessage = _mapAuthError(e.message);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage =
          'Gagal mengirim ulang email verifikasi. Periksa koneksi internetmu.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> resetPassword(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authRepository.sendPasswordResetEmail(email);
      _isLoading = false;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _errorMessage = _mapAuthError(e.message);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage =
          'Gagal mengirim link reset password. Periksa koneksi internetmu.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _notificationService.deleteDeviceToken();
      await _authRepository.signOut();
      await LocalCacheService.instance.clearProfile();
      _user = null;
    } catch (_) {
      _errorMessage = 'Gagal keluar dari akun.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String _mapAuthError(String message) {
    final lower = message.toLowerCase();
    if (lower.contains('invalid login credentials')) {
      return 'Email atau password salah. Silakan periksa kembali.';
    }
    if (lower.contains('email not confirmed')) {
      return 'Email belum diverifikasi. Cek kotak masuk email kampusmu.';
    }
    if (lower.contains('already registered') ||
        lower.contains('user already exists')) {
      return 'Email kampus ini sudah terdaftar. Silakan masuk.';
    }
    if (lower.contains('rate limit') || lower.contains('too many requests')) {
      return 'Terlalu banyak percobaan. Tunggu beberapa saat lalu coba lagi.';
    }
    return 'Terjadi kesalahan autentikasi. Silakan coba lagi.';
  }

  String _mapDatabaseError(String message) {
    final lower = message.toLowerCase();
    if (lower.contains('nim')) {
      return 'NIM sudah terdaftar pada akun lain.';
    }
    if (lower.contains('email')) {
      return 'Email kampus sudah terdaftar.';
    }
    return 'Gagal menyimpan data profil. Silakan coba lagi.';
  }
}
