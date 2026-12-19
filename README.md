# Harmoni Market

**Harmoni Market** adalah aplikasi mobile marketplace jual beli barang bekas khusus mahasiswa Universitas Pendidikan Ganesha (Undiksha) berbasis Flutter dan Supabase. Aplikasi ini memudahkan mahasiswa bertransaksi secara aman menggunakan akun email kampus (`@undiksha.ac.id` / `@student.undiksha.ac.id`), menentukan titik temu (*Cash on Delivery* / COD) di area kampus, serta bernegosiasi langsung melalui chat real-time.

---

## Fitur Utama

- **Autentikasi Email Kampus:** Registrasi, verifikasi email, dan login khusus domain `@undiksha.ac.id` dan `@student.undiksha.ac.id`.
- **Beranda, Pencarian & Filter Kategori:** Jelajahi barang bekas berdasarkan kategori (*Buku*, *Elektronik*, *Perabot kos*, *Praktikum*, *Lainnya*) dengan cache lokal untuk akses saat koneksi terputus.
- **Pasang & Edit Iklan + Titik COD:** Unggah hingga 3 foto dari kamera/galeri, lengkapi detail barang, dan pilih titik COD interaktif di peta menggunakan GPS.
- **Draft Offline (SQLite) & Auto-Sync:** Simpan iklan sebagai draft lokal saat offline dan unggah otomatis/manual ketika koneksi kembali tersedia.
- **Favorit & Info Penurunan Harga:** Simpan barang incaran dan pantau perubahan harga.
- **Chat Negosiasi Real-Time:** Daftar percakapan dengan badge unread, ruang chat real-time (Supabase Realtime), status baca, serta tombol cepat **COD**.
- **Notifikasi & Profil Pengguna:** Notifikasi pesan/iklan, halaman Profil Saya, Edit Profil (foto avatar, jurusan, WhatsApp, bio), dan Tentang Aplikasi.

---

## Tech Stack

- **Framework:** Flutter (Dart, Material 3)
- **State Management:** `provider` (`ChangeNotifier`)
- **Backend & Realtime:** `supabase_flutter` (Auth, PostgreSQL + Row Level Security, Storage, Realtime)
- **Penyimpanan Lokal:** `sqflite` (draft offline) & `shared_preferences` (cache beranda)
- **Fitur Perangkat:** `image_picker`, `geolocator`, `flutter_map`, `connectivity_plus`, `flutter_local_notifications`
- **Arsitektur:** `Screen → Provider → Repository → Model`

---

## Anggota Kelompok & Pembagian Modul

Proyek UAS Pengembangan Aplikasi Mobile:

| Peran | NIM | Nama | Modul & Task |
|---|---|---|---|
| **Anggota 1 (Ketua)** | `2415051009` | Gede Febri Andrian | Setup Repo, Supabase & RLS, Tema UI/UX, Auth, Main Shell Bottom Nav (`T01`–`T05`) |
| **Anggota 2** | `2415051096` | Made Pasek Merta Sujati | Beranda, Detail Barang, Profil Penjual, Favorit, Notifikasi (`T06`–`T10`) |
| **Anggota 3** | `2415051035` | Neza Aulia Safitri | Pasang/Edit Iklan, Pilih Titik COD, Iklan Saya, Draft Offline SQLite (`T11`–`T15`) |
| **Anggota 4** | `2415051051` | Juberta Kalvarisman Waruwu | Daftar Chat, Ruang Chat Realtime, Profil Saya, Edit Profil, About, Rilis APK (`T16`–`T20`) |

---

## Cara Setup & Menjalankan di Lokal

### 1. Prasyarat
- Flutter SDK (`>= 3.x`)
- Akun & proyek Supabase yang sudah menjalankan skema tabel (`profiles`, `listings`, `favorites`, `conversations`, `messages`, `notifications`), RLS, dan Storage buckets (`listing-images`, `avatars`).

### 2. Konfigurasi Environment
Salin file contoh `.env.example` menjadi `.env` (jangan commit `.env` ke Git) dan isi kredensial Supabase Anda:

```env
SUPABASE_URL=https://your-project-id.supabase.co
SUPABASE_ANON_KEY=your-supabase-anon-key
```

### 3. Instalasi Dependensi & Jalankan Aplikasi

```bash
flutter pub get
flutter run --dart-define=SUPABASE_URL=https://your-project-id.supabase.co --dart-define=SUPABASE_ANON_KEY=your-supabase-anon-key
```

### 4. Build APK Rilis (Android)

```bash
flutter build apk --release --dart-define=SUPABASE_URL=https://your-project-id.supabase.co --dart-define=SUPABASE_ANON_KEY=your-supabase-anon-key
```

File APK hasil build akan tersedia di `build/app/outputs/flutter-apk/app-release.apk`.

---

## Dokumentasi Proyek

- [AGENTS.md](AGENTS.md) — Panduan kerja tim dan aturan agen AI
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — Rancangan arsitektur & skema database Supabase
- [docs/TASKS.md](docs/TASKS.md) — Breakdown task `T01`–`T20`
