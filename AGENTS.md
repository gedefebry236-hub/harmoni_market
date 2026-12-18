# AGENTS.md — Panduan Kerja Agen AI Proyek Harmoni Market

Dokumen ini adalah kontrak kerja bersama antara seluruh anggota tim (4 orang) dan agen AI (Antigravity, Cursor, GitHub Copilot, Claude, ChatGPT, atau Gemini) dalam membangun aplikasi Flutter **Harmoni Market** (*Jual beli barang bekas khusus mahasiswa*) untuk Proyek UAS Pengembangan Aplikasi Mobile.

Seluruh agen AI **WAJIB** membaca dan mematuhi dokumen ini, `docs/PRD.md`, `docs/ARCHITECTURE.md`, dan `docs/TASKS.md` sebelum menulis atau mengubah kode apa pun.

---

## 1. Konteks Singkat Proyek
- **Nama Aplikasi:** Harmoni Market
- **Masalah & Solusi:** Marketplace khusus mahasiswa berbasis email kampus (`@undiksha.ac.id` / `@student.undiksha.ac.id`) dengan fitur pencarian & filter kategori, pasang iklan (maks. 3 foto dari kamera/galeri), pemilihan titik COD di kampus (GPS/peta), chat negosiasi real-time, favorit, notifikasi pesan baru, dan penyimpanan draft offline.
- **Tech Stack:**
  - **Framework:** Flutter (Dart, Material 3)
  - **State Management:** `provider` (`ChangeNotifier`)
  - **Backend:** Supabase (Auth, PostgreSQL + Row Level Security, Storage, Realtime)
  - **Penyimpanan Lokal:** `sqflite` / `shared_preferences` (draft iklan offline & cache beranda)
  - **Fitur Perangkat:** `image_picker` (Kamera/Galeri), `geolocator` + peta (`flutter_map` / OpenStreetMap), `connectivity_plus`, notifikasi in-app / lokal (`flutter_local_notifications`).
- **Non-Goals (Jangan Dibuat):** Pembayaran in-app, integrasi ekspedisi/kurir, rating & ulasan penjual, panel admin kompleks.

---

## 2. Arsitektur & Konvensi Kode (Seragam untuk 4 Anggota)
Seluruh anggota wajib mengikuti pola **`Screen → Provider → Repository`** yang dirinci di `docs/ARCHITECTURE.md`:
1. **Screen (`lib/screens/<fitur>/`)**:
   - Hanya menangani UI, layout, validasi form dasar (`GlobalKey<FormState>`), dan memanggil method di `Provider`.
   - **DILARANG** memanggil `SupabaseClient` atau query database/SQLite langsung dari dalam Widget/Screen.
   - Setiap screen yang memuat data asinkron **WAJIB** menangani 4 kondisi: `loading`, `data`, `empty` (data kosong), dan `error` (termasuk gagal koneksi/offline).
2. **Provider (`lib/providers/`)**:
   - Menggunakan `ChangeNotifier`, menyimpan state (`isLoading`, `errorMessage`, list/model data), memanggil `Repository`, dan memanggil `notifyListeners()`.
3. **Repository (`lib/repositories/`)**:
   - Satu-satunya layer yang berkomunikasi dengan Supabase (`SupabaseClient`) atau penyimpanan lokal (`LocalDatabase` / `SharedPreferences`).
   - Memetakan response JSON/Map ke model Dart di `lib/models/`.
4. **Model (`lib/models/`)**:
   - Immutable/clean Dart classes dengan `fromJson`, `toJson`, dan `copyWith`.

### Konvensi Penamaan
- **File & Folder:** `snake_case` (contoh: `listing_detail_screen.dart`, `listing_provider.dart`).
- **Class & Enum:** `PascalCase` (contoh: `ListingDetailScreen`, `ListingStatus`).
- **Variabel & Method:** `camelCase`.
- **Bahasa UI:** Bahasa Indonesia konsisten sesuai desain UI/UX  (contoh: *Masuk*, *Daftar akun*, *Beranda*, *Pasang iklan*, *Pilih titik COD*, *Iklan saya*, *Draft offline*).

---

## 3. Pedoman Desain UI/UX (Sesuai Mockup Harmoni Market)
Agen AI wajib menjaga konsistensi visual di seluruh 18 layar (1 Splash + 17 Screen Fungsional):
- **Palet Warna (`lib/core/theme/app_colors.dart`):**
  - **Primary (Teal):** `#0E6B64` (tombol utama, bubble chat pengirim, chip aktif, header splash, badge logo).
  - **Accent (Oranye):** `#F97316` (FAB `+` di tengah bottom bar, tombol `+ Pasang iklan`, pin peta COD, badge unread chat, logo `KP` di splash).
  - **Background:** `#F8FAFB` / `#FFFFFF` untuk permukaan kartu dengan border halus `#E5E7EB`.
  - **Semantic Colors:** Error `#DC2626`, Warning/Offline `#FEF3C7` (teks `#92400E`), Light Teal Pill `#E6F4F1`.
- **Bottom Navigation Bar:** 5 slot tetap pada layar utama (`Beranda`, `Chat`, FAB oranye `+` di tengah untuk *Pasang iklan*, `Favorit`, `Profil`).
- **Komponen:** Gunakan `AppTheme` dan widget bersama di `lib/widgets/` (misal `ListingCard`, `StatusBadge`, `EmptyStateView`, `ErrorStateView`) agar tidak menduplikasi kode UI antar-anggota.

---

## 4. Aturan Keamanan & Konfigurasi
1. **DILARANG KERAS** menuliskan `SUPABASE_URL`, `SUPABASE_ANON_KEY`, API key, token, atau password secara hardcoded di dalam kode sumber atau file yang di-commit ke Git.
2. Gunakan `--dart-define` atau file `.env` yang sudah didaftarkan di `.gitignore` (sediakan `.env.example` berisi placeholder saja).
3. Validasi hak akses data wajib mengandalkan **Row Level Security (RLS)** di Supabase (misal: hanya pemilik iklan yang bisa `UPDATE`/`DELETE` iklannya sendiri), bukan hanya pengecekan di sisi UI.
4. Validasi domain email kampus wajib diterapkan di sisi UI/Provider (hanya menerima email berakhiran `@undiksha.ac.id` atau `@student.undiksha.ac.id`, sesuai kesepakatan tim) maupun konfigurasi autentikasi.

---

## 5. Aturan Alur Kerja Vibe Coding Terstruktur (Worksheet 11b)
1. **Kerjakan Per Task:** Ambil 1 task dari `docs/TASKS.md` (misal `T03`) sesuai penanggung jawabnya. Jangan mengerjakan task milik anggota lain atau melakukan *one-shot prompt* untuk seluruh aplikasi sekaligus.
2. **Uji Sebelum Commit:** Pastikan aplikasi berjalan tanpa error di HP/emulator, uji skenario normal dan skenario negatif (input kosong, offline, izin GPS ditolak).
3. **Aturan Emas SE (Paham Kode):** Jangan pernah `git commit` kode buatan AI yang belum dipahami. Jika ada fungsi yang kurang jelas, minta AI menjelaskannya baris demi baris terlebih dahulu.
4. **Format Commit Git:** Gunakan akun GitHub pribadi masing-masing dan sertakan ID Task di pesan commit, contoh:
   `T05: implementasi list beranda, pencarian, dan filter kategori`

---

## 6. Aturan Wajib Pencatatan AI-Log (Otomatis oleh Agen)
Setiap kali selesai mengerjakan satu task, fitur, atau perbaikan bug:
1. Agen **WAJIB** otomatis menambahkan catatan baru (*append*, jangan hapus catatan lama) ke berkas `docs/ai-log/<NIM_atau_Nama>.md`.
2. Isi setiap catatan wajib singkat dan memuat:
   - **Tanggal & ID Task** (misal: `2026-12-10 | T03 - Form Pasang Iklan`)
   - **Prompt Asli:** *(salin persis perintah pengguna apa adanya, jangan diubah)*
   - **Tindakan Agen:** *(maks. 4 baris: ringkasan solusi & daftar file yang diubah)*
   - **Verifikasi Mahasiswa:** *[diisi mahasiswa setelah cek di HP & paham kodenya]*
3. **Dilarang** menulis API key, token, atau password ke dalam `ai-log`.

*(Catatan: Jika anggota menggunakan AI versi web browser seperti ChatGPT/Gemini Web, salin dan tempel catatan dengan format yang sama secara manual ke `docs/ai-log/<NIM_atau_Nama>.md` sebelum melakukan commit.)*
