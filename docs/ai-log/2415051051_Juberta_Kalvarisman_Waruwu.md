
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
