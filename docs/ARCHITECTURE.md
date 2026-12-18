# ARCHITECTURE.md — Rancangan Arsitektur Harmoni Market

Dokumen ini menjadi acuan teknis bersama bagi seluruh anggota tim agar struktur folder, alur data, skema database Supabase, penyimpanan lokal, navigasi 18 layar (1 Splash + 17 Screen Fungsional), dan pedoman UI/UX tetap seragam.

---

## 1. Pola Arsitektur: `Screen → Provider → Repository`

```
┌───────────────────────────┐
│   Screen / UI (Widgets)   │  Validasi form, render loading/empty/error/data
└─────────────┬─────────────┘
              │ panggil method & watch state
              ▼
┌───────────────────────────┐
│   Provider (ChangeNotifier)│  State management, orkestrasi online/offline
└─────────────┬─────────────┘
              │ panggil method data
              ▼
┌───────────────────────────┐
│        Repository         │  Akses Supabase (REST/Realtime/Storage) & Lokal (SQLite)
└───────────────────────────┘
```

### Aturan Layer
1. **UI / Screen (`lib/screens/`)**: Tidak boleh mengakses `SupabaseClient` atau SQLite secara langsung. Selalu membaca state dari `Provider` dan menampilkan 4 state wajib (`loading`, `data`, `empty`, `error`).
2. **Provider (`lib/providers/`)**: Menyimpan state UI, memanggil `Repository`, menangani `try/catch` error menjadi pesan ramah pengguna berbahasa Indonesia.
3. **Repository (`lib/repositories/`)**: Bertanggung jawab atas serialisasi JSON/Map ke `Model`, query Supabase, upload foto ke Supabase Storage, dan sinkronisasi draft lokal.

---

## 2. Struktur Folder Proyek Flutter (`lib/`)

```text
lib/
├── main.dart                     # Inisialisasi Supabase (.env/--dart-define), SQLite, MultiProvider
├── core/
│   ├── config/
│   │   └── env_config.dart       # Membaca SUPABASE_URL & SUPABASE_ANON_KEY (tanpa hardcode)
│   ├── constants/
│   │   ├── app_categories.dart   # Daftar kategori: Semua, Buku, Elektronik, Perabot kos, Praktikum, Lainnya
│   │   └── campus_domains.dart   # Whitelist domain email kampus (@undiksha.ac.id, @student.undiksha.ac.id)
│   ├── theme/
│   │   ├── app_colors.dart       # Palet warna resmi (Teal #0E6B64, Oranye #F97316, dll.)
│   │   └── app_theme.dart        # ThemeData Material 3 (InputDecoration, ElevatedButton, Card)
│   └── utils/
│       ├── currency_formatter.dart # Format Rp 45.000
│       └── validators.dart       # Validasi email kampus, NIM, judul min 5 char, nomor WA 08...
├── models/
│   ├── profile_model.dart
│   ├── listing_model.dart
│   ├── favorite_model.dart
│   ├── conversation_model.dart
│   ├── message_model.dart
│   ├── draft_listing_model.dart
│   └── notification_model.dart
├── repositories/
│   ├── auth_repository.dart
│   ├── profile_repository.dart
│   ├── listing_repository.dart
│   ├── favorite_repository.dart
│   ├── chat_repository.dart
│   ├── local_draft_repository.dart
│   └── notification_repository.dart
├── providers/
│   ├── auth_provider.dart
│   ├── profile_provider.dart
│   ├── listing_provider.dart
│   ├── favorite_provider.dart
│   ├── chat_provider.dart
│   ├── draft_provider.dart
│   └── notification_provider.dart
├── screens/
│   ├── main_shell_screen.dart    # Bottom Navigation Bar (Beranda, Chat, FAB +, Favorit, Profil)
│   ├── auth/
│   │   ├── splash_screen.dart            # Halaman 1 (Splash)
│   │   ├── login_screen.dart             # Screen 1: Masuk
│   │   ├── register_screen.dart          # Screen 2: Daftar akun
│   │   └── verify_email_screen.dart      # Screen 3: Cek email kamu
│   ├── home/
│   │   ├── home_screen.dart              # Screen 4: Beranda (search, filter kategori, list)
│   │   └── listing_detail_screen.dart    # Screen 5: Detail Barang (carousel, penjual, COD, simpan/chat)
│   ├── listing/
│   │   ├── listing_form_screen.dart      # Screen 6: Pasang iklan (Tambah/Edit, maks 3 foto)
│   │   ├── pick_cod_screen.dart          # Screen 7: Pilih titik COD (Peta + GPS)
│   │   ├── my_listings_screen.dart       # Screen 11: Iklan saya (Tab Aktif & Terjual)
│   │   └── offline_drafts_screen.dart    # Screen 12: Draft offline (Menunggu / Gagal)
│   ├── chat/
│   │   ├── chat_list_screen.dart         # Screen 8: Daftar Chat
│   │   ├── chat_room_screen.dart         # Screen 9: Ruang Chat (realtime + tombol cepat COD)
│   │   └── notifications_screen.dart     # Screen 13: Notifikasi
│   ├── favorite/
│   │   └── favorites_screen.dart         # Screen 10: Favorit (info harga turun & hapus)
│   └── profile/
│       ├── profile_screen.dart           # Screen 14: Profil Saya
│       ├── edit_profile_screen.dart      # Screen 15: Edit Profil
│       ├── seller_profile_screen.dart    # Screen 16: Profil Penjual
│       └── about_screen.dart             # Screen 17: Tentang aplikasi (NIM & Nama Anggota)
└── widgets/
    ├── listing_card.dart
    ├── status_badge.dart
    ├── empty_state_view.dart
    └── error_state_view.dart
```

---

## 3. Skema Database Supabase (PostgreSQL)

Sesuai `docs/PRD.md` dan data yang ditampilkan pada UI/UX Harmoni Market:

### A. Tabel `profiles`
Menyimpan data mahasiswa yang terhubung 1:1 dengan `auth.users`.
| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | `uuid` (PK, FK → `auth.users.id`) | ID pengguna Supabase Auth |
| `full_name` | `text` (NOT NULL) | Nama lengkap mahasiswa |
| `nim` | `text` (NOT NULL, UNIQUE) | Nomor Induk Mahasiswa |
| `email` | `text` (NOT NULL, UNIQUE) | Email kampus terverifikasi |
| `major` | `text` | Jurusan / Program Studi |
| `whatsapp_number` | `text` (nullable) | Opsional, format `08...` (10–13 digit) |
| `bio` | `text` (nullable) | Bio singkat penjual/pembeli |
| `avatar_url` | `text` (nullable) | URL foto profil di Supabase Storage |
| `created_at` | `timestamptz` | Default `now()` (untuk teks "Bergabung Agustus 2026") |

### B. Tabel `listings`
Menyimpan iklan barang bekas mahasiswa.
| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | `uuid` (PK, default `gen_random_uuid()`) | ID iklan |
| `seller_id` | `uuid` (FK → `profiles.id`, NOT NULL) | Pemilik iklan |
| `title` | `text` (NOT NULL) | Judul barang (min. 5 karakter) |
| `price` | `integer` (NOT NULL) | Harga dalam Rupiah (`> 0`) |
| `previous_price` | `integer` (nullable) | Untuk menampilkan label *"Harga turun Rp ..."* di Favorit |
| `category` | `text` (NOT NULL) | `Buku`, `Elektronik`, `Perabot kos`, `Praktikum`, `Lainnya` |
| `condition` | `text` (NOT NULL) | Contoh: `Bekas, mulus`, `Normal, baterai awet`, `Seperti baru` |
| `description` | `text` (NOT NULL) | Deskripsi barang |
| `image_urls` | `text[]` (NOT NULL) | Array URL foto (maks. 3 foto) |
| `cod_location_name` | `text` (NOT NULL) | Nama titik COD (misal: *Perpustakaan Undiksha, lantai 1*) |
| `cod_lat` | `double precision` (NOT NULL) | Latitude titik COD |
| `cod_lng` | `double precision` (NOT NULL) | Longitude titik COD |
| `status` | `text` (NOT NULL, default `'active'`) | `'active'` atau `'sold'` |
| `views_count` | `integer` (default `0`) | Jumlah dilihat (ditampilkan di *Iklan saya*) |
| `created_at` | `timestamptz` | Default `now()` |

### C. Tabel `favorites`
Menyimpan daftar barang favorit per akun.
| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | `uuid` (PK, default `gen_random_uuid()`) | ID favorit |
| `user_id` | `uuid` (FK → `profiles.id`, NOT NULL) | Mahasiswa yang menyimpan |
| `listing_id` | `uuid` (FK → `listings.id` ON DELETE CASCADE) | Barang yang disimpan |
| `created_at` | `timestamptz` | Default `now()` |
| *Constraint* | `UNIQUE (user_id, listing_id)` | Mencegah duplikasi favorit |

### D. Tabel `conversations`
Menyimpan ruang percakapan antara pembeli dan penjual untuk satu barang tertentu.
| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | `uuid` (PK, default `gen_random_uuid()`) | ID percakapan |
| `listing_id` | `uuid` (FK → `listings.id` ON DELETE CASCADE) | Barang yang dibahas |
| `buyer_id` | `uuid` (FK → `profiles.id`, NOT NULL) | Mahasiswa pembeli |
| `seller_id` | `uuid` (FK → `profiles.id`, NOT NULL) | Mahasiswa penjual |
| `last_message` | `text` | Preview pesan terakhir untuk layar *Daftar Chat* |
| `last_message_at` | `timestamptz` | Waktu pesan terakhir |
| `created_at` | `timestamptz` | Default `now()` |
| *Constraint* | `UNIQUE (listing_id, buyer_id, seller_id)` | Satu ruang chat per pasang pembeli-penjual-barang |

### E. Tabel `messages`
Menyimpan isi pesan chat (mendukung Supabase Realtime).
| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | `uuid` (PK, default `gen_random_uuid()`) | ID pesan |
| `conversation_id` | `uuid` (FK → `conversations.id` ON DELETE CASCADE) | Referensi percakapan |
| `sender_id` | `uuid` (FK → `profiles.id`, NOT NULL) | Pengirim pesan |
| `content` | `text` (NOT NULL) | Isi pesan |
| `is_read` | `boolean` (default `false`) | Status terbaca (`10:24 · Terbaca` & badge unread) |
| `created_at` | `timestamptz` | Default `now()` |

### F. Tabel `notifications`
Menyimpan notifikasi in-app (pesan baru, pertanyaan barang, status iklan).
| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | `uuid` (PK, default `gen_random_uuid()`) | ID notifikasi |
| `user_id` | `uuid` (FK → `profiles.id`, NOT NULL) | Penerima notifikasi |
| `type` | `text` (NOT NULL) | `'chat'`, `'listing_inquiry'`, `'listing_status'` |
| `title` | `text` (NOT NULL) | Contoh: *Rizky mengirim pesan baru* |
| `body` | `text` (NOT NULL) | Preview isi pesan/info |
| `reference_id` | `uuid` (nullable) | ID percakapan atau iklan terkait |
| `is_read` | `boolean` (default `false`) | Status sudah dibaca (*Tandai dibaca*) |
| `created_at` | `timestamptz` | Default `now()` |

### G. Supabase Storage Buckets
1. `listing-images` (Public read, Authenticated insert/delete own folder `<user_id>/*`) — menyimpan foto barang maks. 3 per iklan.
2. `avatars` (Public read, Authenticated insert/update own file `<user_id>.jpg`) — menyimpan foto profil.

---

## 4. Aturan Keamanan & Row Level Security (RLS)
Semua tabel wajib mengaktifkan RLS (`ALTER TABLE ... ENABLE ROW LEVEL SECURITY`):
- **`profiles`**: Semua user terautentikasi boleh `SELECT`; hanya `auth.uid() = id` yang boleh `INSERT` / `UPDATE`.
- **`listings`**: Semua user terautentikasi boleh `SELECT` iklan dengan `status = 'active'` atau milik sendiri; hanya `auth.uid() = seller_id` yang boleh `INSERT`, `UPDATE`, dan `DELETE`.
- **`favorites`**: Hanya `auth.uid() = user_id` yang boleh `SELECT`, `INSERT`, `DELETE`.
- **`conversations` & `messages`**: Hanya `buyer_id` atau `seller_id` yang terlibat di `conversations` yang boleh `SELECT` dan `INSERT` pesan, serta `UPDATE` status `is_read`.
- **`notifications`**: Hanya `auth.uid() = user_id` yang boleh `SELECT` dan `UPDATE` (`is_read`).
- **API Keys**: `SUPABASE_URL` dan `SUPABASE_ANON_KEY` disuntikkan via `--dart-define` atau `.env` (masuk `.gitignore`).

---

## 5. Penyimpanan Lokal (Offline-First Draft & Cache)
Menggunakan **SQLite (`sqflite`)** dan **`shared_preferences`**:
1. **Tabel Lokal `draft_listings` (SQLite):**
   - Kolom: `local_id` (TEXT PK), `title`, `price`, `category`, `condition`, `description`, `local_image_paths` (JSON array path file lokal), `cod_location_name`, `cod_lat`, `cod_lng`, `sync_status` (`'pending'` / `'failed'`), `error_message`, `updated_at`.
   - Saat user menyimpan di *Pasang iklan* dalam kondisi offline (`connectivity_plus`) atau gagal upload foto, data otomatis tersimpan ke `draft_listings` dan muncul di layar **Draft offline** dengan badge *Menunggu* atau *Gagal*.
   - Ketika koneksi kembali online atau user menekan *Kirim sekarang* / *Coba lagi*, `DraftProvider` mengunggah foto ke Supabase Storage lalu `INSERT` ke tabel `listings`, kemudian menghapus draft lokal.
2. **Cache Beranda (`shared_preferences`):**
   - Menyimpan daftar iklan aktif terakhir (JSON) agar Beranda tetap dapat menampilkan data cache dengan banner informasi saat koneksi terputus.

---

## 6. Peta Navigasi & Integrasi Fitur Perangkat
- **Auth Gate:** `SplashScreen` → cek sesi Supabase Auth → jika belum login ke `LoginScreen` (bisa ke `RegisterScreen` → `VerifyEmailScreen`); jika sudah login ke `MainShellScreen`.
- **Main Shell (Bottom Nav 5 Slot):**
  1. `Beranda` → `ListingDetailScreen` → `SellerProfileScreen` / `ChatRoomScreen` / `NotificationsScreen`
  2. `Chat` → `ChatRoomScreen` (mendukung tombol cepat `COD` untuk menyisipkan titik/jadwal COD)
  3. **FAB `+` (Oranye)** → `ListingFormScreen` → `PickCodScreen`
  4. `Favorit` → `ListingDetailScreen`
  5. `Profil` → `EditProfileScreen`, `MyListingsScreen` (Edit / Tandai terjual / Hapus), `OfflineDraftsScreen`, `AboutScreen`
- **Fitur Perangkat:**
  - **Kamera & Galeri:** `image_picker` (kompresi gambar sebelum upload agar ringan).
  - **GPS & Peta:** `geolocator` untuk tombol *Gunakan lokasi saya* + `flutter_map` (OpenStreetMap) dengan fallback tetap bisa menggeser/tap pin di peta kampus meskipun izin GPS ditolak.
  - **Notifikasi:** Listener Supabase Realtime pada tabel `messages`/`notifications` memicu `flutter_local_notifications` dan memperbarui halaman `Notifikasi`.
