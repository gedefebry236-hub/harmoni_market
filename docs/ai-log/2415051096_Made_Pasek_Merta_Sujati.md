## 2026-12-19 | T06 - Screen Beranda (Daftar Iklan, Search, Filter Kategori & Cache)

- **Prompt Asli:**
  > Saya adalah Anggota 2 (2415051096 Made Pasek Merta Sujati) di proyek Flutter + Supabase "Harmoni Market".
  > Saat ini kita akan mengerjakan task **T06 — Screen Beranda (Daftar Iklan, Search, Filter Kategori & Cache)**. Jangan mengubah kode fitur Anggota 1, 3, atau 4.
  >
  > File yang harus dibuat:
  > - lib/models/listing_model.dart
  > - lib/repositories/listing_repository.dart
  > - lib/providers/listing_provider.dart
  > - lib/widgets/listing_card.dart
  > - lib/screens/home/home_screen.dart
  >
  > Ketentuan teknis & UI:
  > - Header menampilkan sapaan "Halo, <Nama>", avatar inisial, dan ikon menuju Notifikasi.
  > - Search bar dan chip kategori horizontal: Semua, Buku, Elektronik, Perabot kos, Praktikum, Lainnya.
  > - Kartu barang menampilkan foto, judul, harga (format Rp ...), kondisi, dan titik COD.
  > - Iklan berstatus 'sold' tidak ditampilkan.
  > - Simpan cache daftar iklan terakhir menggunakan `shared_preferences` sebagai fallback saat offline.
  > - Sediakan state loading, empty ("Tidak ada hasil"), dan error koneksi.
  > - Kode bersih tanpa komentar yang tidak perlu.
  >
  > Setelah selesai, jalankan `flutter analyze` dan laporkan hasilnya.Gunakan gambar terlampir sebagai referensi utama tata letak UI/UX, sambil tetap mengikuti warna tema Harmoni Market (#0E6B64 dan #F97316) serta arsitektur Provider & Repository.
- **Tindakan Agen:**
  - Membuat model, repository Supabase + cache `shared_preferences`, dan provider filter/pencarian iklan aktif (`status != 'sold'`).
  - Membuat `ListingCard` dan `HomeScreen` sesuai mockup halaman Beranda (header sapaan, ikon notifikasi dengan badge opsional, avatar inisial, search bar, chip kategori, banner offline, state loading/empty/error, pull-to-refresh).
  - Menambahkan dependency `provider`, `supabase_flutter`, dan `shared_preferences` ke `pubspec.yaml` karena belum tersedia di branch ini.
  - File dibuat/diubah: `lib/models/listing_model.dart`, `lib/repositories/listing_repository.dart`, `lib/providers/listing_provider.dart`, `lib/widgets/listing_card.dart`, `lib/screens/home/home_screen.dart`, `pubspec.yaml`, `pubspec.lock`. Hasil `flutter analyze`: `No issues found! (ran in 17.2s)`.
- **Verifikasi Mahasiswa:** *[diisi mahasiswa setelah cek di HP & paham kodenya]*

## 2026-12-19 | T07 - Screen Detail Barang

- **Prompt Asli:**
  > Sekarang lanjutkan ke task **T07 — Screen Detail Barang**. Jangan mengubah kode fitur Anggota 1, 3, atau 4.
  >
  > File yang harus dibuat:
  > - lib/screens/home/listing_detail_screen.dart
  >
  > Ketentuan teknis & UI:
  > - Carousel foto barang (maks. 3 foto yang bisa digeser).
  > - Judul, harga, chip kategori & kondisi, serta deskripsi lengkap.
  > - Kartu penjual dengan tombol "Lihat profil" (navigasi ke SellerProfileScreen).
  > - Kartu "Titik COD" dengan tombol "Lihat peta".
  > - Tombol "Simpan" (toggle favorit) dan tombol "Chat penjual" (membuka/membuat percakapan di ChatRoomScreen).
  > - Tambahkan increment `views_count` di Supabase saat halaman dibuka.
  > - Kode bersih tanpa komentar yang tidak perlu.
  >
  > Setelah selesai, jalankan `flutter analyze` dan laporkan hasilnya.Gunakan gambar terlampir sebagai referensi utama tata letak UI/UX, sambil tetap mengikuti warna tema Harmoni Market (#0E6B64 dan #F97316) serta arsitektur Provider & Repository.
- **Tindakan Agen:**
  - Membuat `ListingDetailScreen` sesuai mockup halaman Detail Barang (carousel maks. 3 foto dengan indikator halaman, tombol kembali melayang, judul, harga + harga coret jika turun, chip kategori & kondisi, deskripsi, kartu penjual dengan `Lihat profil`, kartu `Titik COD` dengan `Lihat peta` + bottom sheet fallback, serta bottom bar `Simpan` & `Chat penjual`).
  - Menambahkan `incrementViewsCount` dan `fetchSellerSummary` di `ListingRepository` dan `ListingProvider` (milik Anggota 2) agar widget tetap patuh pada pola `Screen → Provider → Repository`.
  - File dibuat/diubah: `lib/screens/home/listing_detail_screen.dart`, `lib/repositories/listing_repository.dart`, `lib/providers/listing_provider.dart`.
  - Hasil `flutter analyze`: `No issues found! (ran in 5.5s)`.
- **Verifikasi Mahasiswa:** *[diisi mahasiswa setelah cek di HP & paham kodenya]*

## 2026-12-19 | T08 - Screen Profil Penjual

- **Prompt Asli:**
  > Sekarang lanjutkan ke task **T08 — Screen Profil Penjual**. Jangan mengubah kode fitur Anggota 1, 3, atau 4.
  >
  > File yang harus dibuat:
  > - lib/screens/profile/seller_profile_screen.dart
  >
  > Ketentuan teknis & UI:
  > - Tampilkan avatar, nama penjual, jurusan, tanggal bergabung (contoh: "Bergabung Agustus 2026"), dan bio.
  > - Statistik penjual: "X iklan aktif" dan "Y terjual".
  > - Daftar "Iklan aktif" milik penjual tersebut; saat kartu ditekan, buka ListingDetailScreen.
  > - Data diambil dari Supabase.
  > - Kode bersih tanpa komentar yang tidak perlu.
  >
  > Setelah selesai, jalankan `flutter analyze` dan laporkan hasilnya.Gunakan gambar terlampir sebagai referensi utama tata letak UI/UX, sambil tetap mengikuti warna tema Harmoni Market (#0E6B64 dan #F97316) serta arsitektur Provider & Repository.
- **Tindakan Agen:**
  - Membuat `SellerProfileScreen` sesuai mockup halaman Profil Penjual (avatar foto/inisial, nama penjual, jurusan & format `"Bergabung <Bulan> <Tahun>"`, bio, statistik `"X iklan aktif"` & `"Y terjual"`, daftar kartu iklan aktif dengan navigasi ke `ListingDetailScreen`, pull-to-refresh, serta state loading/empty/error).
  - Menambahkan `fetchSellerProfile`, `fetchSellerActiveListings`, dan `fetchSellerSoldCount` di `ListingRepository` serta model ringkas `SellerProfileData` & `loadSellerProfileData` di `ListingProvider`.
  - File dibuat/diubah: `lib/screens/profile/seller_profile_screen.dart`, `lib/repositories/listing_repository.dart`, `lib/providers/listing_provider.dart`.
  - Hasil `flutter analyze`: `No issues found! (ran in 5.2s)`.
- **Verifikasi Mahasiswa:** *[diisi mahasiswa setelah cek di HP & paham kodenya]*

## 2026-12-19 | T09 - Screen Favorit & Info Penurunan Harga

- **Prompt Asli:**
  > Sekarang lanjutkan ke task **T09 — Screen Favorit & Info Penurunan Harga**. Jangan mengubah kode fitur Anggota 1, 3, atau 4.
  >
  > File yang harus dibuat:
  > - lib/models/favorite_model.dart
  > - lib/repositories/favorite_repository.dart
  > - lib/providers/favorite_provider.dart
  > - lib/screens/favorite/favorites_screen.dart
  >
  > Ketentuan teknis & UI:
  > - Tampilkan jumlah barang favorit ("X barang disimpan").
  > - Tampilkan info "Harga turun Rp ..." jika `previous_price > price`.
  > - Tombol "Hapus" untuk menghapus favorit dan langsung memperbarui daftar.
  > - Tap pada item membuka ListingDetailScreen.
  > - Tersimpan per akun di tabel `favorites` Supabase.
  > - Kode bersih tanpa komentar yang tidak perlu.
  >
  > Setelah selesai, jalankan `flutter analyze` dan laporkan hasilnya.Gunakan gambar terlampir sebagai referensi utama tata letak UI/UX, sambil tetap mengikuti warna tema Harmoni Market (#0E6B64 dan #F97316) serta arsitektur Provider & Repository.
- **Tindakan Agen:**
  - Membuat `FavoriteModel` (termasuk relasi nested `listings` + nama penjual & helper `priceDrop`), `FavoriteRepository` (CRUD tabel `favorites` Supabase per `user_id`), dan `FavoriteProvider` (load, optimistic `removeFavorite` dengan rollback jika gagal, serta `toggleFavorite` siap pakai di `ListingDetailScreen`).
  - Membuat `FavoritesScreen` sesuai mockup halaman Favorit (header `"X barang disimpan"`, kartu item dengan foto, judul, harga, penjual, info `"Harga turun Rp ..."`, tombol `"Hapus"`, navigasi ke `ListingDetailScreen` & `SellerProfileScreen`, pull-to-refresh, serta state loading/empty/error).
  - File dibuat: `lib/models/favorite_model.dart`, `lib/repositories/favorite_repository.dart`, `lib/providers/favorite_provider.dart`, `lib/screens/favorite/favorites_screen.dart`.
  - Hasil `flutter analyze`: `No issues found! (ran in 5.5s)`.
- **Verifikasi Mahasiswa:** *[diisi mahasiswa setelah cek di HP & paham kodenya]*

## 2026-12-19 | T10 - Screen Notifikasi & Notifikasi Pesan Baru

- **Prompt Asli:**
  > Sekarang lanjutkan ke task **T10 — Screen Notifikasi & Notifikasi Pesan Baru**. Jangan mengubah kode fitur Anggota 1, 3, atau 4.
  >
  > File yang harus dibuat:
  > - lib/models/notification_model.dart
  > - lib/repositories/notification_repository.dart
  > - lib/providers/notification_provider.dart
  > - lib/screens/chat/notifications_screen.dart
  >
  > Ketentuan teknis & UI:
  > - Daftar notifikasi dengan highlight background khusus untuk item yang belum dibaca.
  > - Aksi "Tandai dibaca" di pojok kanan atas untuk menandai semua notifikasi sebagai terbaca.
  > - Listener Supabase Realtime pada tabel `notifications` / `messages` untuk memicu notifikasi lokal menggunakan `flutter_local_notifications` saat pesan baru masuk.
  > - Kode bersih tanpa komentar yang tidak perlu.
  >
  > Setelah selesai, jalankan `flutter analyze` dan laporkan hasilnya.Gunakan gambar terlampir sebagai referensi utama tata letak UI/UX, sambil tetap mengikuti warna tema Harmoni Market (#0E6B64 dan #F97316) serta arsitektur Provider & Repository.
- **Tindakan Agen:**
  - Menambahkan dependency `flutter_local_notifications` ke `pubspec.yaml` dan membuat `NotificationModel`, `NotificationRepository` (fetch, `markAllAsRead`, `markAsRead`, serta Realtime channel untuk `notifications` dan `messages`), serta `NotificationProvider` (state notifikasi, inisialisasi & tampilkan notifikasi lokal saat ada insert baru).
  - Membuat `NotificationsScreen` sesuai mockup halaman Notifikasi (highlight `#E6F4F1` untuk item belum dibaca, tombol `"Tandai dibaca"` di kanan atas, ikon `!` kuning untuk status iklan, pull-to-refresh, serta state loading/empty/error).
  - File dibuat/diubah: `lib/models/notification_model.dart`, `lib/repositories/notification_repository.dart`, `lib/providers/notification_provider.dart`, `lib/screens/chat/notifications_screen.dart`, `pubspec.yaml`, `pubspec.lock`.
  - Hasil `flutter analyze`: `No issues found! (ran in 4.1s)`.
- **Verifikasi Mahasiswa:** *[diisi mahasiswa setelah cek di HP & paham kodenya]*

