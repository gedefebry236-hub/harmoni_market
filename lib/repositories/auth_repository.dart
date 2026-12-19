import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/profile_model.dart';

class AuthRepository {
  AuthRepository({SupabaseClient? client}) : _injectedClient = client;

  final SupabaseClient? _injectedClient;

  SupabaseClient get _client => _injectedClient ?? Supabase.instance.client;

  User? get currentUser => _client.auth.currentUser;

  Session? get currentSession => _client.auth.currentSession;

  bool get isEmailVerified => currentUser?.emailConfirmedAt != null;

  Stream<AuthState> get onAuthStateChange => _client.auth.onAuthStateChange;

  Future<User?> getVerifiedSessionUser() async {
    final session = _client.auth.currentSession;
    if (session == null) {
      return null;
    }

    if (session.isExpired) {
      final response = await _client.auth.refreshSession();
      final refreshedUser = response.user;
      if (refreshedUser == null || refreshedUser.emailConfirmedAt == null) {
        return null;
      }
      return refreshedUser;
    }

    final user = _client.auth.currentUser;
    if (user == null || user.emailConfirmedAt == null) {
      return null;
    }
    return user;
  }

  Future<User?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    final user = response.user;
    if (user != null && response.session != null) {
      await _ensureProfileFromMetadata(user);
    }
    return user;
  }

  Future<User?> signUpWithCampusEmail({
    required String fullName,
    required String nim,
    required String email,
    required String password,
  }) async {
    final cleanName = fullName.trim();
    final cleanNim = nim.trim();
    final cleanEmail = email.trim().toLowerCase();

    final response = await _client.auth.signUp(
      email: cleanEmail,
      password: password,
      data: {
        'full_name': cleanName,
        'nim': cleanNim,
      },
    );

    final user = response.user;
    if (user == null) {
      return null;
    }

    final profile = ProfileModel(
      id: user.id,
      fullName: cleanName,
      nim: cleanNim,
      email: cleanEmail,
    );

    try {
      await _client.from('profiles').upsert(profile.toJson());
    } on PostgrestException {
      if (response.session != null) {
        rethrow;
      }
    }

    return user;
  }

  Future<void> resendVerificationEmail(String email) async {
    await _client.auth.resend(
      type: OtpType.signup,
      email: email.trim().toLowerCase(),
    );
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _client.auth.resetPasswordForEmail(email.trim());
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Future<void> _ensureProfileFromMetadata(User user) async {
    final existing = await _client
        .from('profiles')
        .select('id')
        .eq('id', user.id)
        .maybeSingle();
    if (existing != null) {
      return;
    }

    final metadata = user.userMetadata ?? const <String, dynamic>{};
    final fullName = (metadata['full_name'] as String?)?.trim() ?? '';
    final nim = (metadata['nim'] as String?)?.trim() ?? '';
    final email = user.email?.trim().toLowerCase() ?? '';
    if (fullName.isEmpty || nim.isEmpty || email.isEmpty) {
      return;
    }

    await _client.from('profiles').upsert(
          ProfileModel(
            id: user.id,
            fullName: fullName,
            nim: nim,
            email: email,
          ).toJson(),
        );
  }
}
