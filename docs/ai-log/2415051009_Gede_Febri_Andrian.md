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

