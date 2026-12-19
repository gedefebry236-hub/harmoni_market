import 'package:supabase_flutter/supabase_flutter.dart';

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
    return response.user;
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _client.auth.resetPasswordForEmail(email.trim());
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }
}
