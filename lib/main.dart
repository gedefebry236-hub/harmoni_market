import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/env_config.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EnvConfig.load();

  await Supabase.initialize(
    url: EnvConfig.supabaseUrl,
    publishableKey: EnvConfig.supabaseAnonKey,
  );

  runApp(const HarmoniMarketApp());
}

class HarmoniMarketApp extends StatelessWidget {
  const HarmoniMarketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Harmoni Market',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const _T01SetupPlaceholder(),
    );
  }
}

class _T01SetupPlaceholder extends StatelessWidget {
  const _T01SetupPlaceholder();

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
                'HM',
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
