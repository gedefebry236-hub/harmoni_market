
## 2026-12-19 | T16 - Screen Daftar Chat & Badge Unread

- **Prompt Asli:**
  > Saya adalah Anggota 4 (2415051051 Juberta Kalvarisman Waruwu) di proyek Flutter + Supabase "Harmoni Market".
  > Saat ini kita akan mengerjakan task **T16 — Screen Daftar Chat & Badge Unread** saja. Jangan mengubah kode fitur Anggota 1, 2, atau 3.
  >
  > File yang harus dibuat:
  > - lib/models/conversation_model.dart
  > - lib/repositories/chat_repository.dart
  > - lib/providers/chat_provider.dart
  > - lib/screens/chat/chat_list_screen.dart
  >
  > Ketentuan teknis & UI:
  > - Gunakan tema resmi Harmoni Market: Teal (#0E6B64) dan Oranye (#F97316).
  > - Ikuti arsitektur Screen -> Provider -> Repository -> Model menggunakan `supabase_flutter`.
  > - Tampilkan avatar inisial, nama lawan bicara, preview pesan terakhir, waktu (misal: 10:24, Kemarin, Senin), dan badge oranye (#F97316) jumlah pesan belum dibaca jika > 0.
  > - Daftar percakapan diurutkan dari pesan terbaru.
  > - Sediakan state loading, kosong, dan error menggunakan widget bersama yang sudah ada di proyek.
  > - Saat ruang chat dibuka, reset badge unread.
  > - Jangan menulis API key hardcoded. Kode bersih tanpa komentar yang tidak perlu.
  >
  > Gunakan gambar terlampir sebagai referensi utama tata letak UI/UX, sambil tetap mengikuti warna tema Harmoni Market (#0E6B64 dan #F97316) serta arsitektur Provider & Repository.

- **Tindakan Agen:**
  - Membuat model `ConversationModel` (`lib/models/conversation_model.dart`) dengan `fromJson`, `toJson`, `copyWith`, inisial lawan bicara, dan timestamp pengurutan.
  - Membuat `ChatRepository` (`lib/repositories/chat_repository.dart`) untuk mengambil daftar percakapan, menghitung pesan belum dibaca, menandai terbaca, dan listener Supabase Realtime.
  - Membuat `ChatProvider` (`lib/providers/chat_provider.dart`) dengan state loading/error/data, pengurutan terbaru, dan optimistik reset badge unread (`markAsRead`).
  - Membuat `ChatListScreen` (`lib/screens/chat/chat_list_screen.dart`) sesuai mockup referensi dan tema Harmoni Market (`#0E6B64`, `#F97316`) beserta state loading, kosong, dan error.

- **Verifikasi Mahasiswa:** *[diisi mahasiswa setelah cek di HP & paham kodenya]*

## 2026-12-19 | T17 - Screen Ruang Chat Realtime & Tombol Cepat COD

- **Prompt Asli:**
  > Kerjakan task T17 untuk proyek Flutter Harmoni Market pada branch feat/chat-profile-about.
  >
  > Buat fitur Ruang Chat Realtime menggunakan Supabase Realtime (tabel messages & conversations):
  > 1. Perbarui lib/repositories/chat_repository.dart dan lib/providers/chat_provider.dart untuk:
  >    - Stream/subscribe pesan realtime berdasarkan conversation_id.
  >    - Kirim pesan baru ke Supabase dan perbarui last_message serta updated_at pada conversations.
  >    - Tandai pesan sebagai sudah dibaca (is_read = true) saat ruang chat dibuka.
  > 2. Screen: lib/screens/chat/chat_room_screen.dart
  >    - AppBar: avatar inisial/foto dan nama lawan bicara.
  >    - Banner info barang di bawah AppBar (judul barang dan harga, misal: Buku Kalkulus Edisi 8 - Rp 45.000).
  >    - Bubble chat: pesan lawan bicara di kiri (putih/abu muda), pesan sendiri di kanan (Teal #0E6B64 teks putih) beserta jam dan status terbaca.
  >    - Input bar di bawah: tombol cepat "COD" (mengirim pesan template ajakan COD), field "Tulis pesan...", dan tombol "Kirim".
  >
  > Aturan:
  > - Gunakan warna tema Harmoni Market (#0E6B64 Teal dan #F97316 Oranye).
  > - Pastikan kode bersih tanpa komentar yang tidak perlu.
  > - Gunakan gambar terlampir sebagai referensi utama tata letak UI/UX, sambil tetap mengikuti warna tema Harmoni Market (#0E6B64 dan #F97316) serta arsitektur Provider & Repository.

- **Tindakan Agen:**
  - Membuat `MessageModel` (`lib/models/message_model.dart`) untuk data pesan chat (`id`, `conversation_id`, `sender_id`, `content`, `is_read`, `created_at`).
  - Memperbarui `ChatRepository` (`lib/repositories/chat_repository.dart`) dan `ChatProvider` (`lib/providers/chat_provider.dart`) dengan `streamMessages`, `sendMessage` (insert `messages` + update `last_message` & `last_message_at` di `conversations`), dan `openChatRoom` (`markAsRead`).
  - Membuat `ChatRoomScreen` (`lib/screens/chat/chat_room_screen.dart`) sesuai mockup referensi dan tema `#0E6B64` / `#F97316`, lengkap dengan banner info barang, bubble chat, status baca, dan tombol cepat `COD`.
  - Menghubungkan navigasi default `ChatListScreen` (`lib/screens/chat/chat_list_screen.dart`) ke `ChatRoomScreen`.

- **Verifikasi Mahasiswa:** *[diisi mahasiswa setelah cek di HP & paham kodenya]*

## 2026-12-19 | T18 - Screen Profil Saya & Edit Profil

- **Prompt Asli:**
  > Kerjakan task T18 untuk proyek Flutter Harmoni Market pada branch feat/chat-profile-about.
  >
  > Buat fitur Profil Saya dan Edit Profil yang terhubung ke Supabase (tabel profiles dan Storage bucket 'avatars'):
  > 1. Repository: lib/repositories/profile_repository.dart (ambil profil user login, update profil, dan upload foto profil ke bucket 'avatars').
  > 2. Provider: lib/providers/profile_provider.dart (kelola state data profil, loading, error, dan upload avatar).
  > 3. Screen 1: lib/screens/profile/profile_screen.dart
  >    - Tampilkan avatar (inisial jika belum ada foto), nama lengkap, NIM, jurusan, dan email kampus.
  >    - Tombol "Edit profil" menuju EditProfileScreen.
  >    - Daftar menu: "Iklan saya", "Favorit", "Draft offline", "Tentang aplikasi", dan tombol "Keluar" (logout dari Supabase Auth).
  > 4. Screen 2: lib/screens/profile/edit_profile_screen.dart
  >    - Header dengan tombol "Batal", judul "Edit profil", dan tombol "Simpan".
  >    - Fitur "Ganti foto" (ambil dari galeri dan upload ke Supabase Storage bucket 'avatars').
  >    - Form input: Nama lengkap, Jurusan, Nomor WhatsApp (opsional, validasi diawali 08 dan 10-13 digit), dan Bio singkat.
  >
  > Aturan:
  > - Gunakan warna tema Harmoni Market (#0E6B64 Teal dan #F97316 Oranye).
  > - Pastikan kode bersih tanpa komentar yang tidak perlu.
  > - Gunakan gambar terlampir sebagai referensi utama tata letak UI/UX, sambil tetap mengikuti warna tema Harmoni Market (#0E6B64 dan #F97316) serta arsitektur Provider & Repository.

- **Tindakan Agen:**
  - Membuat `ProfileModel` (`lib/models/profile_model.dart`) sesuai skema tabel `profiles` di `docs/ARCHITECTURE.md`.
  - Membuat `ProfileRepository` (`lib/repositories/profile_repository.dart`) dan `ProfileProvider` (`lib/providers/profile_provider.dart`) untuk fetch profil, update profil, upload avatar ke bucket `avatars`, dan `signOut`.
  - Membuat `ProfileScreen` (`lib/screens/profile/profile_screen.dart`) sesuai mockup referensi (avatar/inisial, nama, NIM · jurusan, email, tombol *Edit profil*, menu kartu, tombol *Keluar* dengan dialog konfirmasi).
  - Membuat `EditProfileScreen` (`lib/screens/profile/edit_profile_screen.dart`) dengan header *Batal | Edit profil | Simpan*, *Ganti foto* (`image_picker`), serta validasi nama lengkap dan nomor WhatsApp (`08...`, 10–13 digit).

- **Verifikasi Mahasiswa:** *[diisi mahasiswa setelah cek di HP & paham kodenya]*

## 2026-12-19 | T19 - Screen Tentang Aplikasi (About)

- **Prompt Asli:**
  > Kerjakan task T19 untuk proyek Flutter Harmoni Market pada branch feat/chat-profile-about.
  >
  > Buat halaman Tentang Aplikasi:
  > 1. Screen: lib/screens/profile/about_screen.dart
  >    - AppBar dengan tombol kembali dan judul "Tentang aplikasi".
  >    - Logo kotak oranye (#F97316) bertuliskan "HM", nama aplikasi "Harmoni Market", keterangan "Versi 1.0.0 Proyek UAS Pengembangan Aplikasi Mobile".
  >    - Kartu "Anggota kelompok" berisi daftar seluruh anggota:
  >      - 2415051009 — Gede Febri Andrian (Ketua)
  >      - 2415051096 — Made Pasek Merta Sujati
  >      - 2415051035 — Neza Aulia Safitri
  >      - 2415051051 — Juberta Kalvarisman Waruwu
  >
  > Aturan:
  > - Gunakan warna tema Harmoni Market (#0E6B64 Teal dan #F97316 Oranye).
  > - Pastikan kode bersih tanpa komentar yang tidak perlu.
  > - Gunakan gambar terlampir sebagai referensi utama tata letak UI/UX, sambil tetap mengikuti warna tema Harmoni Market (#0E6B64 dan #F97316) serta arsitektur Provider & Repository.

- **Tindakan Agen:**
  - Membuat `AboutScreen` (`lib/screens/profile/about_screen.dart`) dengan AppBar *Kembali | Tentang aplikasi*, logo kotak oranye `#F97316` bertuliskan `HM`, info versi aplikasi, dan kartu *Anggota kelompok* berisi 4 NIM & nama anggota.
  - Menghubungkan menu *Tentang aplikasi* pada `ProfileScreen` (`lib/screens/profile/profile_screen.dart`) ke `AboutScreen`.

- **Verifikasi Mahasiswa:** *[diisi mahasiswa setelah cek di HP & paham kodenya]*

## 2026-12-19 | T20 - README, Finalisasi Dokumentasi & Pengecekan Akhir (T16–T20)

- **Prompt Asli:**
  > Kerjakan task T20 untuk proyek Flutter Harmoni Market pada branch feat/chat-profile-about.
  >
  > 1. Perbarui README.md di root folder proyek agar rapi dan profesional:
  >    - Deskripsi singkat aplikasi Harmoni Market (marketplace barang bekas mahasiswa Undiksha).
  >    - Daftar fitur utama, tech stack (Flutter, Provider, Supabase, SQLite).
  >    - Daftar 4 anggota kelompok beserta NIM dan pembagian modul.
  >    - Cara setup lokal (.env, flutter pub get, flutter run).
  > 2. Pastikan file docs/ai-log/2415051051_Juberta.md (atau sesuaikan dengan file ai-log yang sudah ada) berisi ringkasan pengerjaan task T16 hingga T20.
  > 3. Jalankan pengecekan flutter analyze dan pastikan tidak ada error pada file yang dikerjakan.
  > 4. Berikan perintah terminal untuk build APK rilis (flutter build apk --release).

- **Tindakan Agen:**
  - Memperbarui `README.md` dengan deskripsi Harmoni Market, fitur utama, tech stack, daftar 4 anggota kelompok & pembagian modul, serta panduan setup lokal dan build APK rilis.
  - Melengkapi catatan AI-Log untuk seluruh task Anggota 4 (`T16`–`T20`) di `docs/ai-log/2415051051_Juberta_Kalvarisman_Waruwu.md`.

- **Verifikasi Mahasiswa:** *[diisi mahasiswa setelah cek di HP & paham kodenya]*
