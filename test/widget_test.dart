import 'package:flutter_test/flutter_test.dart';
import 'package:harmoni_market/main.dart';
import 'package:harmoni_market/providers/auth_provider.dart';
import 'package:harmoni_market/repositories/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeAuthRepository extends AuthRepository {
  @override
  Future<User?> getVerifiedSessionUser() async => null;
}

void main() {
  testWidgets('SplashScreen renders branding and routes unauthenticated to /login',
      (WidgetTester tester) async {
    final authProvider = AuthProvider(authRepository: _FakeAuthRepository());

    await tester.pumpWidget(HarmoniMarketApp(authProvider: authProvider));

    expect(find.text('KP'), findsOneWidget);
    expect(find.text('Harmoni Market'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    expect(find.text('Masuk'), findsWidgets);
  });
}
