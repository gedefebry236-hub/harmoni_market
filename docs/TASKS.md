# TASKS.md — Breakdown Tugas Proyek Harmoni Market

Dokumen ini memecah pengembangan aplikasi **Harmoni Market** menjadi task-task kecil ber-ID (`T01`–`T20`) yang dibagi rata ke **4 anggota kelompok** (masing-masing 5 task). Setiap anggota bertanggung jawab penuh atas modulnya (UI Screen → Provider → Repository → pengujian di HP + pencatatan `docs/ai-log/<NIM_atau_Nama>.md`).

> **Petunjuk Tim:** Isi kolom `NIM & Nama` serta `@username` GitHub pada tabel Ringkasan Anggota di bawah sebelum mulai coding, lalu salin ke **Form 5** di Worksheet.

---

## Ringkasan Pembagian Modul (4 Anggota)

| Peran | NIM & Nama | Username GitHub | Modul Utama yang Dipegang | Daftar ID Task |
|---|---|---|---|---|
| **Anggota 1 (Ketua)** | `(2415051009 Gede Febri Andrian)` | `@...` | Setup Repo, Supabase & RLS, Tema UI/UX, Auth (Splash, Login, Register, Verifikasi Email), Main Shell Bottom Nav | `T01`, `T02`, `T03`, `T04`, `T05` |
| **Anggota 2** | `(2415051096 Made Pasek Merta Sujati)` | `@...` | Beranda (Search, Filter, Cache), Detail Barang, Profil Penjual, Favorit, Notifikasi | `T06`, `T07`, `T08`, `T09`, `T10` |
| **Anggota 3** | `(2415051035 Neza Aulia Safitri)` | `@...` | Pasang/Edit Iklan (Kamera/Galeri), Pilih Titik COD (GPS & Peta), Iklan Saya (Tandai Terjual), Draft Offline (SQLite & Sync) | `T11`, `T12`, `T13`, `T14`, `T15` |
| **Anggota 4** | `(2415051051 Juberta Kalvarisman Waruwu)` | `@...` | Daftar Chat, Ruang Chat (Supabase Realtime + Quick COD), Profil Saya, Edit Profil, About, Rilis APK | `T16`, `T17`, `T18`, `T19`, `T20` |

---

## Daftar Task Detail

### Anggota 1 (Ketua) — Fondasi, Keamanan, Autentikasi & Shell Navigasi (`US-01`)

- [ ] **T01 — Setup Project Flutter, Konfigurasi Env, Tema & Skema Supabase**
  - **Penanggung Jawab:** Anggota 1 (Ketua)
  - **File Utama:** `lib/main.dart`, `lib/core/config/env_config.dart`, `lib/core/theme/app_colors.dart`, `lib/core/theme/app_theme.dart`, `.env.example`, `.gitignore`, `supabase/schema.sql`
  - **Deskripsi:** Inisialisasi project Flutter, pasang dependency (`provider`, `supabase_flutter`, `sqflite`, `image_picker`, `geolocator`, `flutter_map`, `connectivity_plus`, `flutter_local_notifications`), buat tema warna resmi Harmoni Market (Teal `#0E6B64`, Oranye `#F97316`), serta eksekusi SQL tabel (`profiles`, `listings`, `favorites`, `conversations`, `messages`, `notifications`) + Storage buckets + RLS di Supabase.
  - **Kriteria Uji:** Aplikasi compile tanpa error; `.env` tidak ikut ter-commit; RLS aktif di semua tabel Supabase; tidak ada API key hardcoded di repo.

- [ ] **T02 — Splash Screen & Auth Gate**
  - **Penanggung Jawab:** Anggota 1 (Ketua)
  - **File Utama:** `lib/screens/auth/splash_screen.dart`, `lib/repositories/auth_repository.dart`, `lib/providers/auth_provider.dart`
  - **Deskripsi:** Buat Splash Screen (latar Teal, logo kotak oranye `KP`, teks *Harmoni Market* & tagline) yang otomatis mengecek sesi login Supabase dan mengarahkan ke *Masuk* atau *Beranda*.
  - **Kriteria Uji:** User yang belum login diarahkan ke `LoginScreen`; user yang sudah login dan terverifikasi langsung masuk ke `MainShellScreen`.

- [ ] **T03 — Screen Masuk (Login) & Lupa Password**
  - **Penanggung Jawab:** Anggota 1 (Ketua)
  - **File Utama:** `lib/screens/auth/login_screen.dart`, `lib/core/utils/validators.dart`
  - **Deskripsi:** Implementasi UI *Masuk* sesuai mockup (header `KP Harmoni Market`, input Email kampus, Password, *Lupa password?*, tombol *Masuk*, link *Daftar*). Tambahkan validasi format email & state loading/error.
  - **Kriteria Uji:** Email tidak valid menampilkan teks merah *"Format email tidak valid"*; password salah menampilkan pesan error ramah; login sukses membuka Beranda.

- [ ] **T04 — Screen Daftar Akun (Register) & Verifikasi Email**
  - **Penanggung Jawab:** Anggota 1 (Ketua)
  - **File Utama:** `lib/screens/auth/register_screen.dart`, `lib/screens/auth/verify_email_screen.dart`, `lib/models/profile_model.dart`
  - **Deskripsi:** Implementasi *Daftar akun* (Nama lengkap, NIM wajib diisi, Email kampus khusus domain `@undiksha.ac.id`/`@student.undiksha.ac.id`, Password min. 8 karakter, Konfirmasi password) + layar *Cek email kamu* dengan tombol *Sudah verifikasi, masuk*, *Kirim ulang email*, dan *Ubah alamat email*.
  - **Kriteria Uji:** Email non-kampus (mis. `@gmail.com`) ditolak; NIM kosong ditolak (*"NIM wajib diisi"*); pendaftaran berhasil membuat baris di `profiles` dan mengirim email verifikasi.

- [ ] **T05 — Main Shell, Bottom Navigation Bar (5 Slot) & Widget State Bersama**
  - **Penanggung Jawab:** Anggota 1 (Ketua)
  - **File Utama:** `lib/screens/main_shell_screen.dart`, `lib/widgets/empty_state_view.dart`, `lib/widgets/error_state_view.dart`, `lib/widgets/status_badge.dart`
  - **Deskripsi:** Buat kerangka navigasi utama dengan 5 slot (`Beranda`, `Chat`, tombol FAB oranye `+` di tengah untuk *Pasang iklan*, `Favorit`, `Profil`) serta widget reusable untuk state kosong dan error koneksi agar dipakai seragam oleh semua anggota.
  - **Kriteria Uji:** Perpindahan antar tab berjalan mulus tanpa rebuild ulang yang menghilangkan state; tombol `+` oranye membuka `ListingFormScreen`.

---

### Anggota 2 — Beranda, Detail Barang, Favorit & Notifikasi (`US-02`, `US-06`, `US-09`)

- [ ] **T06 — Screen Beranda (Daftar Iklan, Search, Filter Kategori & Cache)**
  - **Penanggung Jawab:** Anggota 2
  - **File Utama:** `lib/screens/home/home_screen.dart`, `lib/models/listing_model.dart`, `lib/repositories/listing_repository.dart`, `lib/providers/listing_provider.dart`, `lib/widgets/listing_card.dart`
  - **Deskripsi:** Tampilkan sapaan *"Halo, <Nama>"*, avatar inisial (dan akses ke Notifikasi), search bar, chip kategori horizontal (`Semua`, `Buku`, `Elektronik`, `Perabot kos`, `Praktikum`, `Lainnya`), serta kartu barang (foto, judul, harga `Rp ...`, kondisi, titik COD). Simpan cache daftar terakhir ke `shared_preferences`.
  - **Kriteria Uji:** Pencarian dan filter kategori mengubah daftar iklan; iklan berstatus `sold` tidak muncul; tersedia state loading, empty (*"Tidak ada hasil"*), dan fallback cache/error saat offline.

- [ ] **T07 — Screen Detail Barang**
  - **Penanggung Jawab:** Anggota 2
  - **File Utama:** `lib/screens/home/listing_detail_screen.dart`
  - **Deskripsi:** Implementasi carousel foto barang (maks. 3), judul, harga, chip kategori & kondisi, deskripsi lengkap, kartu penjual (*Lihat profil*), kartu *Titik COD* (*Lihat peta*), tombol *Simpan* (favorit), dan tombol *Chat penjual*. Tambah increment `views_count`.
  - **Kriteria Uji:** Carousel dapat digeser; tombol *Simpan* mengubah status favorit; tombol *Chat penjual* membuka/membuat percakapan di `ChatRoomScreen`.

- [ ] **T08 — Screen Profil Penjual**
  - **Penanggung Jawab:** Anggota 2
  - **File Utama:** `lib/screens/profile/seller_profile_screen.dart`
  - **Deskripsi:** Tampilkan avatar, nama penjual, jurusan & tanggal bergabung (*Bergabung Agustus 2026*), bio, statistik (`X iklan aktif`, `Y terjual`), dan daftar *Iklan aktif* milik penjual tersebut.
  - **Kriteria Uji:** Data penjual dan daftar iklan aktifnya termuat dari Supabase; tap pada kartu iklan membuka `ListingDetailScreen`.

- [ ] **T09 — Screen Favorit & Info Penurunan Harga**
  - **Penanggung Jawab:** Anggota 2
  - **File Utama:** `lib/screens/favorite/favorites_screen.dart`, `lib/models/favorite_model.dart`, `lib/repositories/favorite_repository.dart`, `lib/providers/favorite_provider.dart`
  - **Deskripsi:** Implementasi daftar barang favorit (*"X barang disimpan"*), tampilkan info *"Harga turun Rp ..."* jika `previous_price > price`, tombol *Hapus* favorit, dan navigasi ke `ListingDetailScreen`.
  - **Kriteria Uji:** Favorit tersimpan per akun di Supabase, tetap muncul setelah restart aplikasi, dan tombol *Hapus* langsung memperbarui daftar.

- [ ] **T10 — Screen Notifikasi & Notifikasi Pesan Baru**
  - **Penanggung Jawab:** Anggota 2
  - **File Utama:** `lib/screens/chat/notifications_screen.dart`, `lib/models/notification_model.dart`, `lib/repositories/notification_repository.dart`, `lib/providers/notification_provider.dart`
  - **Deskripsi:** Implementasi daftar notifikasi (*Rizky mengirim pesan baru*, *Sari menanyakan barangmu*, *Iklanmu sudah ditinjau*), aksi *Tandai dibaca* di kanan atas, serta listener Realtime untuk memunculkan notifikasi lokal (`flutter_local_notifications`) saat pesan baru masuk.
  - **Kriteria Uji:** Pesan baru memicu notifikasi; item belum dibaca memiliki highlight background; tombol *Tandai dibaca* mengubah status seluruh notifikasi menjadi terbaca.

---

### Anggota 3 — Penjual, Kamera, Titik COD & Draft Offline (`US-03`, `US-04`, `US-07`, `US-08`)

- [ ] **T11 — Screen Pasang Iklan (Tambah/Edit) & Upload Foto Kamera/Galeri**
  - **Penanggung Jawab:** Anggota 3
  - **File Utama:** `lib/screens/listing/listing_form_screen.dart`
  - **Deskripsi:** Implementasi form *Pasang iklan* (`Batal` | `Pasang iklan` | `Simpan`): pilih maks. 3 foto dari kamera atau galeri (`image_picker`), input Judul (validasi min. 5 karakter), Harga (`> 0`), Kategori dropdown, Deskripsi, dan Titik COD (`Ubah di peta`). Upload foto ke Supabase Storage `listing-images`.
  - **Kriteria Uji:** Judul < 5 karakter atau harga `0`/kosong ditolak; maksimal 3 foto; mode Edit mengisi data lama; saat offline otomatis diarahkan menyimpan sebagai draft lokal (`T14`).

- [ ] **T12 — Screen Pilih Titik COD (Peta Interaktif & GPS)**
  - **Penanggung Jawab:** Anggota 3
  - **File Utama:** `lib/screens/listing/pick_cod_screen.dart`
  - **Deskripsi:** Tampilkan peta (`flutter_map`) dengan pin oranye di tengah/titik terpilih, bottom sheet *Titik dipilih*, tombol *Gunakan lokasi saya* (`geolocator`), dan tombol *Konfirmasi* yang mengembalikan nama lokasi + koordinat (`cod_lat`, `cod_lng`).
  - **Kriteria Uji:** Saat GPS aktif, tombol *Gunakan lokasi saya* memindahkan pin ke posisi user; jika izin GPS ditolak, aplikasi tidak crash dan pengguna tetap bisa memilih titik secara manual di peta.

- [ ] **T13 — Screen Iklan Saya (Tab Aktif & Terjual) & Tandai Terjual**
  - **Penanggung Jawab:** Anggota 3
  - **File Utama:** `lib/screens/listing/my_listings_screen.dart`, `lib/providers/listing_provider.dart`, `lib/repositories/listing_repository.dart`
  - **Deskripsi:** Implementasi tab `Aktif (n)` dan `Terjual (n)`, kartu iklan dengan statistik (`X orang melihat · Y chat masuk`), tombol *Edit*, *Tandai terjual* (mengubah `status` menjadi `'sold'` & menghilangkan iklan dari Beranda), *Hapus* (dengan dialog konfirmasi), dan FAB `+ Pasang iklan`.
  - **Kriteria Uji:** Hanya menampilkan iklan milik akun sendiri; setelah ditandai terjual, iklan berpindah ke tab `Terjual` dan langsung hilang dari `Beranda`; *Hapus* menghapus data di Supabase (RLS).

- [ ] **T14 — Penyimpanan Draft Lokal (SQLite) & Deteksi Koneksi**
  - **Penanggung Jawab:** Anggota 3
  - **File Utama:** `lib/models/draft_listing_model.dart`, `lib/repositories/local_draft_repository.dart`, `lib/providers/draft_provider.dart`
  - **Deskripsi:** Buat database SQLite lokal untuk tabel `draft_listings` (menyimpan teks form + path foto lokal + status `pending`/`failed`). Dengarkan perubahan koneksi via `connectivity_plus` untuk auto-sync saat online kembali.
  - **Kriteria Uji:** Memasang iklan saat mode pesawat tetap tersimpan di SQLite dan bertahan setelah aplikasi ditutup & dibuka kembali.

- [ ] **T15 — Screen Draft Offline & Aksi Kirim Ulang / Coba Lagi**
  - **Penanggung Jawab:** Anggota 3
  - **File Utama:** `lib/screens/listing/offline_drafts_screen.dart`
  - **Deskripsi:** Implementasi banner kuning offline (*"Kamu sedang offline. X draft menunggu dikirim."*), kartu draft dengan badge `Menunggu` atau `Gagal`, tombol *Edit*, *Kirim sekarang*, *Hapus draft*, dan *Coba lagi*.
  - **Kriteria Uji:** Menekan *Kirim sekarang* / *Coba lagi* saat online mengunggah foto ke Storage, menyimpan iklan ke Supabase, dan menghapus draft dari SQLite.

---

### Anggota 4 — Chat Realtime, Profil Pengguna, About & Rilis APK (`US-05`)

- [ ] **T16 — Screen Daftar Chat & Badge Unread**
  - **Penanggung Jawab:** Anggota 4
  - **File Utama:** `lib/screens/chat/chat_list_screen.dart`, `lib/models/conversation_model.dart`, `lib/repositories/chat_repository.dart`, `lib/providers/chat_provider.dart`
  - **Deskripsi:** Tampilkan daftar percakapan dengan avatar inisial, nama lawan bicara, preview pesan terakhir, waktu (*10:24*, *Kemarin*, *Senin*), dan badge oranye jumlah pesan belum dibaca.
  - **Kriteria Uji:** Daftar percakapan diurutkan dari pesan terbaru; badge unread muncul akurat dan hilang setelah ruang chat dibuka.

- [ ] **T17 — Screen Ruang Chat (Supabase Realtime & Tombol Cepat COD)**
  - **Penanggung Jawab:** Anggota 4
  - **File Utama:** `lib/screens/chat/chat_room_screen.dart`, `lib/models/message_model.dart`
  - **Deskripsi:** Header menampilkan lawan bicara + judul barang & harga. Tampilkan bubble chat (kiri abu/putih, kanan Teal `#0E6B64`), status baca (*10:24 · Terbaca*), input bar dengan tombol cepat `COD` (menyisipkan template lokasi/jadwal COD barang), field *Tulis pesan...*, dan tombol *Kirim*. Gunakan Supabase Realtime stream.
  - **Kriteria Uji:** Pesan terkirim tersimpan di `messages` dan langsung muncul di HP lawan bicara secara real-time tanpa refresh manual.

- [ ] **T18 — Screen Profil Saya & Edit Profil**
  - **Penanggung Jawab:** Anggota 4
  - **File Utama:** `lib/screens/profile/profile_screen.dart`, `lib/screens/profile/edit_profile_screen.dart`, `lib/repositories/profile_repository.dart`, `lib/providers/profile_provider.dart`
  - **Deskripsi:** Implementasi *Profil Saya* (avatar, nama, NIM, jurusan, email, menu *Iklan saya*, *Favorit*, *Draft offline*, *Tentang aplikasi*, tombol merah *Keluar*) dan *Edit Profil* (ganti foto avatar ke bucket `avatars`, nama, jurusan, nomor WhatsApp opsional dengan validasi `08` dan `10–13` digit, bio).
  - **Kriteria Uji:** Validasi nomor WA menolak format selain `08...` (10–13 digit); perubahan profil tersimpan di Supabase; *Keluar* menghapus sesi dan kembali ke `LoginScreen`.

- [ ] **T19 — Screen Tentang Aplikasi (About)**
  - **Penanggung Jawab:** Anggota 4
  - **File Utama:** `lib/screens/profile/about_screen.dart`
  - **Deskripsi:** Implementasi halaman *Tentang aplikasi* sesuai mockup (Logo `KP`, *Harmoni Market*, *Versi 1.0.0 · Proyek UAS Pengembangan Aplikasi Mobile*, kartu *Anggota kelompok* berisi NIM & Nama asli **4 anggota kelompok**).
  - **Kriteria Uji:** Halaman *Tentang aplikasi* menampilkan NIM & Nama lengkap seluruh 4 anggota dengan rapi dan tombol *Kembali* berfungsi normal.

- [ ] **T20 — Integrasi Akhir, Pengujian End-to-End & Build Rilis APK**
  - **Penanggung Jawab:** Anggota 4 (dibantu seluruh tim)
  - **File Utama:** `README.md`, `android/app/build.gradle`, GitHub Releases (`app-release.apk`)
  - **Deskripsi:** Lakukan pengujian alur utuh di HP fisik (Register → Beranda → Pasang Iklan + Foto + COD → Chat Realtime → Tandai Terjual → Offline Draft → Profil & About), buat `README.md` cara menjalankan dengan `--dart-define` / `.env`, lalu build APK rilis (`flutter build apk --release --dart-define=...`) dan unggah ke GitHub Releases.
  - **Kriteria Uji:** File APK terpasang dan berjalan lancar di HP Android; seluruh 17 screen fungsional + Splash berfungsi tanpa crash; dokumen `PRD.md`, `AGENTS.md`, `ARCHITECTURE.md`, `TASKS.md`, dan `docs/ai-log/` lengkap di repository.
