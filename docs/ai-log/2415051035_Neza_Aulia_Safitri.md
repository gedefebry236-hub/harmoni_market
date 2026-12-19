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

