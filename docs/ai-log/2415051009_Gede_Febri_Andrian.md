## 2026-12-19 | T01 - Setup Project Flutter, Konfigurasi Env, Tema & Skema Supabase

- **Prompt Asli:**
  > Saya adalah Anggota 1 (2415051009 Gede Febri Andrian) di proyek Flutter + Supabase "Harmoni Market".
  > Saat ini kita akan mengerjakan task **T01 — Setup Project Flutter, Konfigurasi Env, Tema & Skema Supabase**. Jangan mengubah kode fitur Anggota 2, 3, atau 4.
  > File yang harus dibuat/diperbarui: lib/main.dart, lib/core/config/env_config.dart, lib/core/theme/app_colors.dart, lib/core/theme/app_theme.dart, .env.example, .gitignore, supabase/schema.sql
- **Tindakan Agen:**
  - Memasang seluruh dependency proyek (`provider`, `sqflite`, `image_picker`, `geolocator`, `flutter_map`, `connectivity_plus`, `flutter_local_notifications`, `supabase_flutter`, `flutter_dotenv`) dan mendaftarkan aset `.env` pada `pubspec.yaml`.
  - Membuat `EnvConfig` (`lib/core/config/env_config.dart`), palet warna dan tema Material 3 (`lib/core/theme/app_colors.dart`, `lib/core/theme/app_theme.dart`), serta inisialisasi bersih di `lib/main.dart` dan `.env.example` + `.gitignore` tanpa API key hardcoded.
  - Menyusun `supabase/schema.sql` untuk tabel `profiles`, `listings`, `favorites`, `conversations`, `messages`, `notifications`, bucket storage (`listing-images`, `avatars`), kebijakan RLS, dan publikasi Realtime.
- **Verifikasi Mahasiswa:** *[diisi mahasiswa setelah cek di HP & paham kodenya]*

## 2026-12-19 | T02 - Splash Screen & Auth Gate

- **Prompt Asli:**
  > Sekarang lanjutkan ke task **T02 — Splash Screen & Auth Gate**. Jangan mengubah kode fitur Anggota 2, 3, atau 4.
  > File yang harus dibuat: lib/screens/auth/splash_screen.dart, lib/repositories/auth_repository.dart, lib/providers/auth_provider.dart
- **Tindakan Agen:**
  - Membuat `AuthRepository` (`lib/repositories/auth_repository.dart`) untuk pengecekan sesi Supabase, refresh token kedaluwarsa, status verifikasi email, dan sign out.
  - Membuat `AuthProvider` (`lib/providers/auth_provider.dart`) untuk state sesi autentikasi dan method `checkAuthSession()` / `signOut()`.
  - Membuat `SplashScreen` (`lib/screens/auth/splash_screen.dart`) berlatar `#0E6B64` dengan logo oranye `#F97316` bertuliskan `KP`, teks `Harmoni Market`, tagline, serta navigasi otomatis ke `/main` atau `/login` melalui `lib/main.dart`.
- **Verifikasi Mahasiswa:** *[diisi mahasiswa setelah cek di HP & paham kodenya]*

## 2026-12-19 | T03 - Screen Masuk (Login) & Lupa Password

- **Prompt Asli:**
  > Sekarang lanjutkan ke task **T03 — Screen Masuk (Login) & Lupa Password**. Jangan mengubah kode fitur Anggota 2, 3, atau 4.
  > File yang harus dibuat: lib/screens/auth/login_screen.dart, lib/core/utils/validators.dart
- **Tindakan Agen:**
  - Membuat `Validators` (`lib/core/utils/validators.dart`) untuk validasi format email (`"Format email tidak valid"`) dan password.
  - Menambahkan `signInWithEmail` dan `sendPasswordResetEmail` di `AuthRepository` (`lib/repositories/auth_repository.dart`) serta `signIn` dan `resetPassword` dengan pemetaan error ramah pengguna di `AuthProvider` (`lib/providers/auth_provider.dart`).
  - Membuat `LoginScreen` (`lib/screens/auth/login_screen.dart`) sesuai mockup (header `KP Harmoni Market`, input Email kampus, Password + toggle visibility, dialog *Lupa password?*, loading state, error banner, link *Daftar*) dan memperbarui route `/login` di `lib/main.dart`.
- **Verifikasi Mahasiswa:** *[diisi mahasiswa setelah cek di HP & paham kodenya]*

## 2026-12-19 | T04 - Screen Daftar Akun (Register) & Verifikasi Email

- **Prompt Asli:**
  > Sekarang lanjutkan ke task **T04 — Screen Daftar Akun (Register) & Verifikasi Email**. Jangan mengubah kode fitur Anggota 2, 3, atau 4.
  > File yang harus dibuat: lib/screens/auth/register_screen.dart, lib/screens/auth/verify_email_screen.dart, lib/models/profile_model.dart
- **Tindakan Agen:**
  - Membuat `CampusDomains` (`lib/core/constants/campus_domains.dart`), `ProfileModel` (`lib/models/profile_model.dart`), serta validasi NIM, email kampus (`@undiksha.ac.id` / `@student.undiksha.ac.id`), dan password min. 8 karakter di `Validators` (`lib/core/utils/validators.dart`).
  - Menambahkan `signUpWithCampusEmail` (beserta insert/upsert ke tabel `profiles`) dan `resendVerificationEmail` di `AuthRepository` & `AuthProvider`.
  - Membuat `RegisterScreen` (`lib/screens/auth/register_screen.dart`) dan `VerifyEmailScreen` (`lib/screens/auth/verify_email_screen.dart`) dengan tombol *Sudah verifikasi, masuk*, *Kirim ulang email*, dan *Ubah alamat email*, lalu menghubungkan route di `lib/main.dart`.
- **Verifikasi Mahasiswa:** *[diisi mahasiswa setelah cek di HP & paham kodenya]*

## 2026-12-19 | T05 - Main Shell, Bottom Navigation Bar (5 Slot) & Widget State Bersama

- **Prompt Asli:**
  > Sekarang lanjutkan ke task **T05 — Main Shell, Bottom Navigation Bar (5 Slot) & Widget State Bersama**. Jangan mengubah kode fitur Anggota 2, 3, atau 4.
  > File yang harus dibuat: lib/screens/main_shell_screen.dart, lib/widgets/empty_state_view.dart, lib/widgets/error_state_view.dart, lib/widgets/status_badge.dart
- **Tindakan Agen:**
  - Membuat widget bersama `EmptyStateView` (`lib/widgets/empty_state_view.dart`), `ErrorStateView` (`lib/widgets/error_state_view.dart`), dan `StatusBadge` (`lib/widgets/status_badge.dart`).
  - Membuat `MainShellScreen` (`lib/screens/main_shell_screen.dart`) menggunakan `IndexedStack` untuk menjaga state antar tab serta bottom bar 5 slot (`Beranda`, `Chat`, tombol `+` oranye `#F97316`, `Favorit`, `Profil`).
  - Menghubungkan `/main` ke `MainShellScreen` dan menambahkan placeholder `/listing-form` di `lib/main.dart`, serta menambah widget test di `test/widget_test.dart`.
- **Verifikasi Mahasiswa:** *[diisi mahasiswa setelah cek di HP & paham kodenya]*

