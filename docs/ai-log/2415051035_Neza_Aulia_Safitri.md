## 2026-12-19 | T11 - Screen Pasang Iklan (Tambah/Edit) & Upload Foto Kamera/Galeri

- **Prompt Asli:**
  > Saya adalah Anggota 3 (2415051035 Neza Aulia Safitri) di proyek Flutter + Supabase "Harmoni Market".
  > Saat ini kita akan mengerjakan task **T11 — Screen Pasang Iklan (Tambah/Edit) & Upload Foto Kamera/Galeri**. Jangan mengubah kode fitur Anggota 1, 2, atau 4.
  >
  > File yang harus dibuat:
  > - lib/screens/listing/listing_form_screen.dart
  >
  > Ketentuan teknis & UI:
  > - App bar: Batal | Pasang iklan (atau Edit iklan) | Simpan.
  > - Pilih maks. 3 foto dari kamera atau galeri menggunakan `image_picker`.
  > - Input Judul (validasi min. 5 karakter), Harga (validasi > 0), Dropdown Kategori, Deskripsi, dan Titik COD dengan tombol "Ubah di peta" (mengarah ke PickCodScreen).
  > - Upload foto ke Supabase Storage bucket `listing-images`.
  > - Dukung mode Edit (mengisi data iklan lama) dan otomatis arahkan simpan sebagai draft lokal saat offline.
  > - Kode bersih tanpa komentar yang tidak perlu.
  > Gunakan gambar terlampir sebagai referensi utama tata letak UI/UX, sambil tetap mengikuti warna tema Harmoni Market (#0E6B64 dan #F97316) serta arsitektur Provider & Repository.
  >
  > Setelah selesai, jalankan `flutter analyze` dan laporkan hasilnya.
- **Tindakan Agen:**
  - Menambahkan dependency `image_picker` dan `connectivity_plus` pada `pubspec.yaml` (`pubspec.lock`).
  - Membuat `lib/screens/listing/listing_form_screen.dart` sesuai mockup dan warna tema (`#0E6B64`, `#F97316`), mendukung mode tambah/edit, maks. 3 foto kamera/galeri, validasi form, kontrak bucket `listing-images`, tombol "Ubah di peta", dan fallback draft otomatis saat offline via `connectivity_plus`.
  - Tidak mengubah kode fitur Anggota 1, 2, maupun 4; memakai callback (`onSubmit`, `onSaveDraft`, `onPickCodLocation`) agar siap disambungkan ke `ListingProvider`, `DraftProvider`, dan `PickCodScreen`.
- **Verifikasi Mahasiswa:** *[diisi mahasiswa setelah cek di HP & paham kodenya]*

## 2026-12-19 | T12 - Screen Pilih Titik COD (Peta Interaktif & GPS)

- **Prompt Asli:**
  > Sekarang lanjutkan ke task **T12 — Screen Pilih Titik COD (Peta Interaktif & GPS)**. Jangan mengubah kode fitur Anggota 1, 2, atau 4.
  >
  > File yang harus dibuat:
  > - lib/screens/listing/pick_cod_screen.dart
  >
  > Ketentuan teknis & UI:
  > - Peta interaktif menggunakan `flutter_map` dengan pin warna oranye (#F97316) di titik terpilih.
  > - Bottom sheet menampilkan "Titik dipilih", tombol "Gunakan lokasi saya" (`geolocator`), dan tombol "Konfirmasi".
  > - Mengembalikan nama lokasi beserta koordinat (`cod_lat`, `cod_lng`) ke halaman sebelumnya.
  > - Tangani izin GPS yang ditolak dengan aman tanpa crash; pengguna tetap bisa memilih titik manual di peta.
  > - Kode bersih tanpa komentar yang tidak perlu.
  > Gunakan gambar terlampir sebagai referensi utama tata letak UI/UX, sambil tetap mengikuti warna tema Harmoni Market (#0E6B64 dan #F97316) serta arsitektur Provider & Repository.
  >
  > Setelah selesai, jalankan `flutter analyze` dan laporkan hasilnya.
- **Tindakan Agen:**
  - Menambahkan dependency `flutter_map`, `latlong2`, dan `geolocator` pada `pubspec.yaml` (`pubspec.lock`).
  - Membuat `lib/screens/listing/pick_cod_screen.dart` sesuai mockup (`Kembali | Pilih titik COD`, peta interaktif OpenStreetMap dengan pin oranye `#F97316`, kartu bawah `Titik dipilih` + `Gunakan lokasi saya` + `Konfirmasi`).
  - Menggunakan kembali `CodLocationData` dari `listing_form_screen.dart`, menyediakan preset/ubah nama titik COD, callback opsional `onResolveAddress` & `locationFetcher`, serta penanganan aman untuk GPS nonaktif/izin ditolak/permanen tanpa crash.
  - Tidak mengubah kode fitur Anggota 1, 2, maupun 4.
- **Verifikasi Mahasiswa:** *[diisi mahasiswa setelah cek di HP & paham kodenya]*

## 2026-12-19 | T13 - Screen Iklan Saya (Tab Aktif & Terjual) & Tandai Terjual

- **Prompt Asli:**
  > Sekarang lanjutkan ke task **T13 — Screen Iklan Saya (Tab Aktif & Terjual) & Tandai Terjual**. Jangan mengubah kode fitur Anggota 1, 2, atau 4.
  >
  > File yang harus dibuat/diperbarui:
  > - lib/screens/listing/my_listings_screen.dart
  > - Perbarui lib/providers/listing_provider.dart dan lib/repositories/listing_repository.dart jika diperlukan.
  >
  > Ketentuan teknis & UI:
  > - Dua tab: "Aktif (n)" dan "Terjual (n)".
  > - Hanya menampilkan iklan milik akun yang sedang login.
  > - Kartu iklan menampilkan statistik ("X orang melihat · Y chat masuk"), tombol Edit, Tandai terjual (ubah status menjadi 'sold'), dan Hapus (dengan dialog konfirmasi).
  > - FAB "+ Pasang iklan" menuju ListingFormScreen.
  > - Kode bersih tanpa komentar yang tidak perlu.
  > Gunakan gambar terlampir sebagai referensi utama tata letak UI/UX, sambil tetap mengikuti warna tema Harmoni Market (#0E6B64 dan #F97316) serta arsitektur Provider & Repository.
  > Setelah selesai, jalankan `flutter analyze` dan laporkan hasilnya.
- **Tindakan Agen:**
  - Membuat `lib/screens/listing/my_listings_screen.dart` sesuai mockup (`Iklan saya`, tab `Aktif (n)` & `Terjual (n)`, kartu iklan dengan statistik `X orang melihat · Y chat masuk`, tombol `Edit`, `Tandai terjual` → status `'sold'`, dan `Hapus` dengan dialog konfirmasi, serta FAB `+ Pasang iklan` ke `ListingFormScreen`).
  - Menyertakan model `MyListingItem`, filter kepemilikan berdasarkan `currentUserId`, 4 state asinkron (`loading`, `data`, `empty`, `error`), dan integrasi langsung ke `ListingFormScreen` & `PickCodScreen`.
  - Tidak membuat/mengubah `listing_provider.dart` maupun `listing_repository.dart` karena file milik Anggota 2 (T06) tersebut belum ada di branch ini; seluruh aksi disediakan via callback agar mudah dihubungkan saat T06 masuk.
- **Verifikasi Mahasiswa:** *[diisi mahasiswa setelah cek di HP & paham kodenya]*

## 2026-12-19 | T14 - Penyimpanan Draft Lokal (SQLite) & Deteksi Koneksi

- **Prompt Asli:**
  > Sekarang lanjutkan ke task **T14 — Penyimpanan Draft Lokal (SQLite) & Deteksi Koneksi**. Jangan mengubah kode fitur Anggota 1, 2, atau 4.
  >
  > File yang harus dibuat:
  > - lib/models/draft_listing_model.dart
  > - lib/repositories/local_draft_repository.dart
  > - lib/providers/draft_provider.dart
  >
  > Ketentuan teknis:
  > - Buat database SQLite lokal (`sqflite`) dengan tabel `draft_listings` untuk menyimpan teks form, path foto lokal, dan status (`pending`/`failed`).
  > - Dengarkan perubahan koneksi internet menggunakan `connectivity_plus` untuk mendukung auto-sync saat online kembali.
  > - Data draft harus tetap tersimpan meski aplikasi ditutup dan dibuka ulang.
  > - Kode bersih tanpa komentar yang tidak perlu.
  >
  > Setelah selesai, jalankan `flutter analyze` dan laporkan hasilnya.
- **Tindakan Agen:**
  - Menambahkan dependency `sqflite` dan `path` pada `pubspec.yaml` (`pubspec.lock`).
  - Membuat `lib/models/draft_listing_model.dart` (`DraftSyncStatus`, `DraftListingModel` dengan `fromJson`, `toJson`, `copyWith`) sesuai skema `docs/ARCHITECTURE.md`.
  - Membuat `lib/repositories/local_draft_repository.dart` dengan database SQLite `harmoni_market.db` dan tabel `draft_listings` (operasi `getDrafts`, `getDraftById`, `saveDraft`, `updateSyncStatus`, `deleteDraft`, `clearAll`, `close`).
  - Membuat `lib/providers/draft_provider.dart` (`ChangeNotifier`) yang memantau `connectivity_plus`, melakukan auto-sync saat kembali online melalui `DraftSyncHandler`, menjaga status `pending`/`failed`, serta bebas dari perubahan kode Anggota 1, 2, dan 4.
- **Verifikasi Mahasiswa:** *[diisi mahasiswa setelah cek di HP & paham kodenya]*

## 2026-12-19 | T15 - Screen Draft Offline & Aksi Kirim Ulang / Coba Lagi

- **Prompt Asli:**
  > Sekarang lanjutkan ke task **T15 — Screen Draft Offline & Aksi Kirim Ulang / Coba Lagi**. Jangan mengubah kode fitur Anggota 1, 2, atau 4.
  >
  > File yang harus dibuat:
  > - lib/screens/listing/offline_drafts_screen.dart
  >
  > Ketentuan teknis & UI:
  > - Banner kuning offline: "Kamu sedang offline. X draft menunggu dikirim." saat koneksi terputus.
  > - Kartu draft menampilkan badge status "Menunggu" atau "Gagal".
  > - Tombol aksi: Edit, Kirim sekarang / Coba lagi (unggah foto ke Supabase Storage, simpan iklan ke Supabase, lalu hapus draft dari SQLite), dan Hapus draft.
  > - Kode bersih tanpa komentar yang tidak perlu.
  > Gunakan gambar terlampir sebagai referensi utama tata letak UI/UX, sambil tetap mengikuti warna tema Harmoni Market (#0E6B64 dan #F97316) serta arsitektur Provider & Repository.
  > Setelah selesai, jalankan `flutter analyze` dan laporkan hasilnya.
- **Tindakan Agen:**
  - Membuat `lib/screens/listing/offline_drafts_screen.dart` sesuai mockup (`Draft offline`, subjudul, banner kuning offline `"Kamu sedang offline. X draft menunggu dikirim."`, kartu draft dengan badge `Menunggu` / `Gagal`, serta tombol `Edit`, `Kirim sekarang`, `Hapus draft`, dan `Coba lagi`).
  - Menghubungkan layar ke `DraftProvider` (`ListenableBuilder`) untuk memuat draft SQLite, sinkronisasi ulang via `DraftSyncHandler`, dan hapus draft dengan dialog konfirmasi, serta membuka `ListingFormScreen` & `PickCodScreen` saat menekan `Edit`.
  - Menangani 4 state asinkron (`loading`, `data`, `empty`, `error`) dengan `RefreshIndicator`, tanpa mengubah kode fitur Anggota 1, 2, maupun 4.
- **Verifikasi Mahasiswa:** *[diisi mahasiswa setelah cek di HP & paham kodenya]*

## 2026-12-19 | Offline Cache Profil & Draft (shared_preferences)

- **Prompt Asli:**
  > Tolong tambahkan dukungan offline cache agar saat perangkat tidak ada koneksi internet, draf dan data profil tetap tampil di aplikasi Harmoni Market.
- **Tindakan Agen:**
  - Membuat `lib/services/local_cache_service.dart` menggunakan `shared_preferences` untuk menyimpan/membaca JSON profil user, daftar draf, dan draf form aktif.
  - Mengintegrasikan cache profil pada `ProfileProvider`, `AuthProvider` (hapus cache saat logout), dan `ProfileScreen` (banner `Mode Offline - Menampilkan data tersimpan` saat data berasal dari cache).
  - Mengintegrasikan cache draf pada `DraftProvider` (kompatibel web & Android), `OfflineDraftsScreen`, serta auto-save/restore form draf di `ListingFormScreen`.
- **Verifikasi Mahasiswa:** *[diisi mahasiswa setelah cek di HP & paham kodenya]*


