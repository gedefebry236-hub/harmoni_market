import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepository();

  final AuthRepository _authRepository;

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
      await _authRepository.signOut();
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
    if (lower.contains('rate limit') || lower.contains('too many requests')) {
      return 'Terlalu banyak percobaan. Tunggu beberapa saat lalu coba lagi.';
    }
    return 'Terjadi kesalahan autentikasi. Silakan coba lagi.';
  }
}
