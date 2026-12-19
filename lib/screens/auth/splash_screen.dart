import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../providers/auth_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _resolveAuthGate());
  }

  Future<void> _resolveAuthGate() async {
    final authProvider = context.read<AuthProvider>();
    final results = await Future.wait<dynamic>([
      authProvider.checkAuthSession(),
      Future<void>.delayed(const Duration(milliseconds: 1200)),
    ]);

    if (!mounted) {
      return;
    }

    final isAuthenticated = results[0] as bool;
    Navigator.of(context).pushReplacementNamed(
      isAuthenticated ? '/main' : '/login',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(18),
              ),
              alignment: Alignment.center,
              child: const Text(
                'KP',
                style: TextStyle(
                  color: AppColors.surface,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Harmoni Market',
              style: TextStyle(
                color: AppColors.surface,
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Jual beli barang bekas khusus\nmahasiswa',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.primaryLight,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
