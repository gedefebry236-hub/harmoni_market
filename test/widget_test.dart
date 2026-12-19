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

  @override
  Future<User?> signUpWithCampusEmail({
    required String fullName,
    required String nim,
    required String email,
    required String password,
  }) async {
    return User(
      id: 'user-2',
      appMetadata: const {},
      userMetadata: {'full_name': fullName, 'nim': nim},
      aud: 'authenticated',
      email: email,
      createdAt: '2026-12-19T00:00:00Z',
    );
  }

  @override
  Future<void> resendVerificationEmail(String email) async {}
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

  testWidgets('RegisterScreen validates NIM/campus email and navigates to VerifyEmailScreen',
      (WidgetTester tester) async {
    final authProvider = AuthProvider(authRepository: _FakeAuthRepository());

    await tester.pumpWidget(HarmoniMarketApp(authProvider: authProvider));
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('Daftar akun'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Dewi Lestari');
    await tester.enterText(fields.at(2), 'dewi@gmail.com');
    await tester.enterText(fields.at(3), '12345678');
    await tester.enterText(fields.at(4), '12345678');

    await tester.ensureVisible(find.widgetWithText(ElevatedButton, 'Daftar'));
    await tester.tap(find.widgetWithText(ElevatedButton, 'Daftar'));
    await tester.pump();

    expect(find.text('NIM wajib diisi'), findsOneWidget);
    expect(
      find.text(
        'Gunakan email kampus (@undiksha.ac.id atau @student.undiksha.ac.id)',
      ),
      findsOneWidget,
    );

    await tester.enterText(fields.at(1), '2011234567');
    await tester.enterText(fields.at(2), 'dewi@undiksha.ac.id');
    await tester.ensureVisible(find.widgetWithText(ElevatedButton, 'Daftar'));
    await tester.tap(find.widgetWithText(ElevatedButton, 'Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('Cek email kamu'), findsOneWidget);
    expect(find.text('Sudah verifikasi, masuk'), findsOneWidget);
    expect(find.text('Kirim ulang email'), findsOneWidget);
    expect(find.text('Salah email? Ubah alamat email'), findsOneWidget);
  });
}
