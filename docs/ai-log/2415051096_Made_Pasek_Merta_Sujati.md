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

