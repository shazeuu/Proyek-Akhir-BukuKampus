# BukuKampus — Katalog dan Daftar Bacaan

Aplikasi mobile berbasis **Flutter** untuk mencari buku referensi kuliah, mengelola daftar bacaan pribadi, serta mencatat ulasan buku dengan dukungan *offline-first* dan sinkronisasi cloud Firebase.

Dikembangkan sebagai **Proyek Akhir Pemrograman Mobile (BAB XIV — Soal C)**, Program Studi Ilmu Komputer — Konsentrasi Software Engineering, Institut Teknologi Bacharuddin Jusuf Habibie (ITH).

- **Package / Application ID:** `id.ac.ith.bukukampus`
- **Versi:** `1.0.0+1`
- **Proyek Firebase:** `bukukampus-kelompok12`
- **Repository:** `https://github.com/shazeuu/Proyek-Akhir-BukuKampus.git`

---

## Anggota Kelompok & Pembagian Tugas (Kelompok 5 IK24A-SE)

| Nama | NIM | GitHub | Tanggung Jawab Utama |
|---|---|---|---|
| **Hadrian** | `241011054` | [`hdriann01`](https://github.com/hdriann01) | Arsitektur state (`Provider`), integrasi REST API (Open Library & JSONPlaceholder), penyimpanan lokal (`shared_preferences` & SQLite), Firebase Auth, Cloud Firestore & Security Rules, FCM, 12 unit test, 6 widget test, 1 integration test; perbaikan startup katalog default, alur daftar akun tanpa auto-login, dan teks SnackBar ulasan; konfigurasi rilis Android (app icon, splash screen, signing, R8, `APK`/`AAB`), build rilis `d313406`, serta perekaman dan penyuntingan video demo. |
| **Siti Rahmadani Sofyan (Ama)** | `241011061` | [`shazeuu`](https://github.com/shazeuu) | Perancangan UI/UX Hi-Fi (tema Material You Pastel terang/gelap, 11 halaman termasuk Baca Buku, Profil, Notifikasi, dan Riwayat Bacaan), validasi email kampus `@mahasiswa.ith.ac.id`, sinkronisasi `cloudStream`, isolasi riwayat pencarian & notifikasi per akun, konsistensi 5 bab, penambahan 6 unit test & 1 widget test regresi, penyusunan proposal, serta finalisasi laporan akhir. |

## Video Demo

- **Video Demo (Google Drive):** [Demo_BukuKampus_Final_MotionGraphics.mp4](https://drive.google.com/file/d/1vqCGsdiO5Z69RQKaV9rG9PGTDVLyS5aC/view?usp=sharing) (`1080p`, `30 fps`, durasi `04:43`, `46,41 MB`)
- **Folder Google Drive:** [Pemrograman Mobile](https://drive.google.com/drive/folders/1j1-BX14EYFQfX7pLSIaVaoGjM7WnpAzq)

---

## Daftar Fitur Utama

- **Autentikasi Firebase & Sesi Persisten (`AuthGate`):** daftar akun wajib domain `@mahasiswa.ith.ac.id` (tanpa auto-login — menampilkan SnackBar konfirmasi lalu kembali ke tab Masuk dengan email terisi otomatis), masuk, lupa kata sandi (reset email), keluar, serta pemulihan sesi otomatis saat aplikasi dibuka ulang.
- **Katalog & Pencarian Buku (`GET` Open Library):** selalu menampilkan 6 buku bawaan saat startup, pencarian kata kunci dengan `FutureBuilder` (state *loading*, *error*, kosong, dan *timeout* 10 detik), tampilan **List / Grid**, filter kategori, dan *fallback* cache SQLite saat offline.
- **Detail Buku & Baca Buku:** navigasi *passing* objek model `Book`, informasi ringkas, simpan ke daftar bacaan, dan halaman baca per bab.
- **Daftar Bacaan *Offline-First* & *Realtime*:** pengelolaan 3 status (*Ingin Dibaca*, *Sedang Dibaca*, *Selesai*), filter status, penyimpanan lokal SQLite, dan pembacaan *realtime* Cloud Firestore menggunakan `StreamBuilder`.
- **Catatan Ulasan Pribadi (CRUD + Sinkronisasi):** tambah, **edit**, dan hapus ulasan per buku; terhubung ke JSONPlaceholder `POST`, tersimpan sebagai **Draf lokal** saat offline, dan dapat disinkronkan ulang melalui tombol **Sync**.
- **Preferensi Lokal & Isolasi Per Akun (`shared_preferences`):** penyimpanan otomatis **Mode Gelap**, tata letak **Grid / List**, serta **riwayat pencarian**, penanda notifikasi, dan cache NIM yang diisolasi per akun (`uid`).
- **Notifikasi Push (FCM):** permintaan izin Android 13+, penyimpanan *device token* ke Firestore, penanganan 3 kondisi (*Foreground*, *Background*, *Terminated*), serta riwayat pesan di halaman Notifikasi.

---

## Struktur Folder Proyek

```text
Proyek-Akhir-BukuKampus/
├── android/
│   └── app/
│       ├── build.gradle.kts        # Konfigurasi signingConfigs, R8 minify & shrink
│       └── proguard-rules.pro      # Aturan -keep wrapper Flutter untuk R8
├── assets/
│   ├── fonts/                      # Font Poppins (Regular, Medium, SemiBold, Bold, Extra)
│   └── images/                     # LogoBukuKampus.png, splash-logo-bukukampus.png, ITHbulat.png
├── integration_test/
│   └── app_test.dart               # Integration test end-to-end
├── lib/
│   ├── models/                     # Book, ReadingItem, BookReview
│   ├── pages/                      # 11 halaman UI aplikasi
│   ├── services/                   # AuthService, FirestoreService, MessagingService, OpenLibraryService, ReviewApiService
│   ├── state/                      # Provider ChangeNotifier (Auth, Catalog, ReadingList, Review, Theme)
│   ├── storage/                    # PreferencesStorage & LocalDatabase (SQLite)
│   ├── utils/                      # AppColors (tema terang & gelap)
│   ├── auth_gate.dart              # Gerbang sesi autentikasi
│   ├── firebase_options.dart       # Konfigurasi FlutterFire
│   └── main.dart                   # Entry point & MultiProvider
├── test/
│   ├── helpers/fakes.dart          # FakeAuthService & FakeFirestoreService
│   ├── unit/                       # 18 unit test (models, services, states)
│   ├── widget/                     # 6 widget test (login, catalog/reading, review)
│   └── widget_test.dart            # 1 widget test alur utama
├── tool/
│   └── release.ps1                 # Skrip otomatis quality gate + build APK & AAB
├── firebase.json                   # Konfigurasi FlutterFire & Firestore Rules
├── firestore.rules                 # Security Rules owner-only berdasarkan uid
└── pubspec.yaml                    # Dependensi, aset, icon, & native splash
```

---

## Endpoint REST API

| Fungsi | Method | Endpoint |
|---|---|---|
| Pencarian Katalog Buku | `GET` | `https://openlibrary.org/search.json?q={query}&limit=15&fields=key,title,author_name,first_publish_year,cover_i` |
| Kirim Ulasan (Simulasi Tulis) | `POST` | `https://jsonplaceholder.typicode.com/posts` |
| Ambil Contoh Ulasan | `GET` | `https://jsonplaceholder.typicode.com/posts?_limit=5` |

---

## Struktur Penyimpanan Data

### 1. Lokal — `shared_preferences`
- `is_dark_mode` (`bool`) — preferensi tema terang/gelap.
- `is_grid_view` (`bool`) — preferensi tampilan katalog Grid/List.
- `search_history_{uid}` (`List<String>`) — riwayat kata kunci pencarian terakhir (diisolasi per akun, dimulai kosong untuk akun baru).
- `last_seen_notification_at_{uid}` & `cleared_notifications_at_{uid}` (`String` ISO-8601) — penanda status baca dan hapus notifikasi per akun.
- `user_nim_{uid}` & `user_nim_email_{email}` (`String`) — cache lokal NIM mahasiswa per akun.

### 2. Lokal — SQLite (`bukukampus.db`)
| Tabel | Kolom Utama | Kegunaan |
|---|---|---|
| `search_cache` | `id`, `query`, `title`, `author`, `publish_year`, `cover_url`, `cached_at` | Cache hasil pencarian Open Library untuk mode offline. |
| `reading_items` | `book_id`, `title`, `author`, `publish_year`, `cover_url`, `status`, `updated_at`, `is_synced` | Cache daftar bacaan pribadi & status bacaan. |
| `review_drafts` | `id`, `book_id`, `book_title`, `content`, `created_at`, `is_synced` | Draf ulasan lokal saat offline sebelum disinkronkan. |

### 3. Cloud Firestore (`bukukampus-kelompok12`)
| Koleksi | Field Utama |
|---|---|
| `users/{uid}` | `email`, `displayName`, `nim`, `updatedAt`, `fcmToken`, `fcmUpdatedAt` |
| `users/{uid}/reading_list/{bookId}` | `bookId`, `title`, `author`, `publishYear`, `coverUrl`, `status`, `updatedAt` |
| `users/{uid}/reviews/{reviewId}` | `bookId`, `bookTitle`, `content`, `createdAt` |

**Security Rules (`firestore.rules`):** menerapkan *default-deny* di root; akses baca/tulis dibatasi hanya untuk pemilik (`request.auth != null && request.auth.uid == userId`) dengan validasi *allowlist* field, tipe data, panjang string, format ISO-8601/email/URL, serta nilai enum `status` (`ingin_dibaca`, `sedang_dibaca`, `selesai`).

---

## Cara Menjalankan Aplikasi & Pengujian

### Persiapan & Menjalankan Aplikasi
```powershell
flutter pub get
flutter run
```

### Quality Gate & Testing
```powershell
# Analisis statis
flutter analyze

# Unit test (18) + Widget test (7) = 25 test
flutter test

# Integration test pada perangkat/emulator terhubung
flutter test integration_test/app_test.dart
```

### Build Rilis Android (APK & AAB)
```powershell
.\tool\release.ps1
```
Atau secara terpisah:
```powershell
flutter build apk --release
flutter build appbundle --release
```

### Perbandingan Ukuran Build (`commit d313406`)

| Berkas | Ukuran (Byte) | Ukuran (MB) | Keterangan |
|---|---:|---:|---|
| `app-debug.apk` | `192.746.797` | **183,82 MB** | Build debug (JIT, debug symbols). |
| `app-release.apk` | `60.070.459` | **57,29 MB** | Build rilis AOT + R8 *minify/shrink* (−68,8% dari debug APK). |
| `app-release.aab` | `59.937.629` | **57,16 MB** | *Android App Bundle* siap unggah Google Play Console (−68,9% dari debug APK). |

---

## Catatan Keamanan

- Berkas **`android/key.properties`**, **`*.jks`**, dan **`*.keystore`** **sengaja diabaikan oleh `.gitignore`** dan tidak pernah disertakan di repository maupun laporan.
- Untuk membangun rilis bertanda tangan di mesin lain, buat *upload keystore* lokal di luar folder proyek dan konfigurasi `android/key.properties` secara mandiri (bila berkas tersebut tidak tersedia, `build.gradle.kts` otomatis melakukan *fallback* ke *debug signing* untuk kebutuhan pengembangan lokal).
