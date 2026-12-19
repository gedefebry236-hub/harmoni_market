import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmoni_market/main.dart';
import 'package:harmoni_market/providers/auth_provider.dart';
import 'package:harmoni_market/repositories/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeAuthRepository extends AuthRepository {
  _FakeAuthRepository({this.shouldFailLogin = false});

  final bool shouldFailLogin;

  @override
  Future<User?> getVerifiedSessionUser() async => null;

  @override
  Future<User?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (shouldFailLogin) {
      throw const AuthException('Invalid login credentials');
    }
    return User(
      id: 'user-1',
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      email: email,
      emailConfirmedAt: '2026-12-19T00:00:00Z',
      createdAt: '2026-12-19T00:00:00Z',
    );
  }
}

void main() {
  testWidgets('SplashScreen routes unauthenticated user to LoginScreen',
      (WidgetTester tester) async {
    final authProvider = AuthProvider(authRepository: _FakeAuthRepository());

    await tester.pumpWidget(HarmoniMarketApp(authProvider: authProvider));
    expect(find.text('KP'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    expect(find.text('Gunakan email kampusmu untuk melanjutkan'), findsOneWidget);
  });

  testWidgets('LoginScreen validates invalid email and shows error on wrong login',
      (WidgetTester tester) async {
    final authProvider = AuthProvider(
      authRepository: _FakeAuthRepository(shouldFailLogin: true),
    );

    await tester.pumpWidget(HarmoniMarketApp(authProvider: authProvider));
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'bukan-email');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
    await tester.pump();

    expect(find.text('Format email tidak valid'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).first,
      'dewi@undiksha.ac.id',
    );
    await tester.enterText(find.byType(TextFormField).last, 'salah123');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(
      find.text('Email atau password salah. Silakan periksa kembali.'),
      findsOneWidget,
    );
  });
}
