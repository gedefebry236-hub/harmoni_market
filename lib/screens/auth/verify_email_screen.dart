import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../providers/auth_provider.dart';

class VerifyEmailScreen extends StatelessWidget {
  const VerifyEmailScreen({super.key, required this.email});

  final String email;

  Future<void> _resendEmail(BuildContext context) async {
    final authProvider = context.read<AuthProvider>();
    final sent = await authProvider.resendVerificationEmail(email);
    if (!context.mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          sent
              ? 'Email verifikasi dikirim ulang ke $email'
              : (authProvider.errorMessage ?? 'Gagal mengirim ulang email.'),
        ),
        backgroundColor: sent ? AppColors.primary : AppColors.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryLight,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.mail_outline,
                    size: 34,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Cek email kamu',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Text.rich(
                TextSpan(
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    height: 1.5,
                  ),
                  children: [
                    const TextSpan(
                      text: 'Kami sudah mengirim link verifikasi ke ',
                    ),
                    TextSpan(
                      text: email,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const TextSpan(
                      text: '. Klik link tersebut untuk mengaktifkan akun.',
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: authProvider.isLoading
                    ? null
                    : () {
                        authProvider.clearError();
                        Navigator.of(context).pushNamedAndRemoveUntil(
                          '/login',
                          (_) => false,
                        );
                      },
                child: const Text('Sudah verifikasi, masuk'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: authProvider.isLoading
                    ? null
                    : () => _resendEmail(context),
                child: authProvider.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      )
                    : const Text('Kirim ulang email'),
              ),
              const SizedBox(height: 18),
              Center(
                child: TextButton(
                  onPressed: authProvider.isLoading
                      ? null
                      : () {
                          authProvider.clearError();
                          Navigator.of(context)
                              .pushReplacementNamed('/register');
                        },
                  child: const Text(
                    'Salah email? Ubah alamat email',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
