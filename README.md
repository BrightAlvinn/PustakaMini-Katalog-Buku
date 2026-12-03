# PustakaMini: Katalog Buku

Proyek Akhir Mata Kuliah **Pengembangan Aplikasi Mobile (TIN6145)**.  
**PustakaMini** adalah aplikasi katalog buku untuk perpustakaan kecil atau koleksi pribadi dengan fitur manajemen CRUD buku, pencarian & filter kategori, pencatatan status peminjaman, daftar buku favorit, penyimpanan lokal (SQLite & SharedPreferences), autentikasi dan sinkronisasi Cloud Firestore (Firebase BaaS), serta pencarian metadata buku otomatis melalui REST API publik.

---

## Anggota Kelompok

> Silakan isi nama dan NIM anggota kelompok Anda sebelum pengumpulan ZIP & PPT:

| No | Nama Lengkap | NIM | Peran / Pembagian Tugas |
|----|--------------|-----|-------------------------|
| 1 | *(Isi Nama Anggota 1)* | *(NIM)* | UI/Layout, Navigasi, & Widget |
| 2 | *(Isi Nama Anggota 2)* | *(NIM)* | State Management & Penyimpanan Lokal (SQLite/Prefs) |
| 3 | *(Isi Nama Anggota 3)* | *(NIM)* | Firebase Auth, Cloud Firestore, & REST API |

---

## Fitur Utama

1. **Autentikasi & Profil Pengguna (Firebase Auth + Cloud Firestore)**  
   Registrasi akun, login, logout, serta penyimpanan dan pembaruan profil perpustakaan di koleksi `users/{uid}`. Tersedia pula **Mode Demo Lokal (SQLite)** agar aplikasi tetap dapat dicoba sebelum konfigurasi Firebase terpasang.
2. **CRUD Katalog Buku (Firestore + Cache Lokal SQLite)**  
   Tambah, lihat, ubah, dan hapus data buku (judul, penulis, kategori, penerbit, tahun, ISBN, lokasi rak, URL sampul, dan deskripsi). Data tersimpan lokal di SQLite sehingga tetap tersedia saat aplikasi ditutup maupun offline, serta disinkronkan ke Cloud Firestore (`users/{uid}/books/{bookId}`).
3. **Pencarian, Filter, & Pengurutan**  
   Pencarian real-time berdasarkan judul, penulis, ISBN, atau nama peminjam; filter cepat (Semua, Dipinjam, Favorit); filter kategori; serta mode tampilan List/Grid responsif.
4. **Status Peminjaman & Daftar Favorit**  
   Catat siapa peminjam dan tanggal pinjam, tandai pengembalian buku, serta tandai buku favorit dengan satu ketukan.
5. **Pencarian Metadata Buku via REST API (HTTPS)**  
   Ambil judul, penulis, penerbit, tahun terbit, ISBN, deskripsi, dan sampul buku secara otomatis dari **Google Books API** (dengan fallback **Open Library API**).
6. **Pengaturan Persisten (SharedPreferences)**  
   Simpan preferensi Mode Gelap (Dark Mode), tampilan Grid/List, urutan katalog default, dan nama perpustakaan.

---

## Cara Menjalankan Aplikasi

### Prasyarat
- Flutter SDK (versi stabil dengan Dart null safety)
- Android Studio / Android Emulator atau perangkat Android fisik

### 1. Instal Dependensi
```bash
flutter pub get
```

### 2. Hubungkan ke Firebase (Disarankan Sebelum Pengumpulan)
Aplikasi menggunakan **Firebase** (model layanan **BaaS / Backend-as-a-Service** pada **Public Cloud**):
1. Buat proyek baru di [Firebase Console](https://console.firebase.google.com/).
2. Aktifkan **Authentication → Sign-in method → Email/Password**.
3. Aktifkan **Cloud Firestore** (pilih mode test atau atur security rules per `request.auth.uid == userId`).
4. Hubungkan proyek Flutter menggunakan **FlutterFire CLI**:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   Perintah di atas akan memperbarui file `lib/firebase_options.dart` (dan dapat juga meletakkan `android/app/google-services.json`).
   > **Keamanan:** Jangan pernah memasukkan file service account (`*adminsdk*.json`) atau kata sandi pribadi ke dalam arsip ZIP pengumpulan.

### 3. Konfigurasi Kunci REST API (Opsional)
Seluruh konfigurasi REST API berada di satu file terpusat: **`lib/config/api_config.dart`**.
- Endpoint utama: `https://www.googleapis.com/books/v1/volumes` (HTTPS, timeout 12 detik)
- Endpoint cadangan: `https://openlibrary.org/search.json` (HTTPS, tanpa kunci API)
- Jika ingin memakai Google Books API Key pribadi dari Google Cloud Console, jalankan dengan `--dart-define`:
  ```bash
  flutter run --dart-define=GOOGLE_BOOKS_API_KEY=API_KEY_ANDA
  ```

### 4. Jalankan di Emulator / Perangkat Android
```bash
flutter run
```

---

## Akun Uji

- **Mode Demo Lokal (tanpa konfigurasi Firebase):** Ketuk tombol **"Coba Mode Demo Lokal (SQLite)"** di halaman Login (`demo@pustakamini.local`).
- **Akun Firebase Auth (setelah Firebase dihubungkan):**
  - Email: `*(isi email akun uji yang dibuat di Firebase)*`
  - Kata Sandi: `*(isi kata sandi uji, minimal 6 karakter)*`

---

## Tabel Pemetaan Modul ke File dan Layar

| Modul | Implementasi di Aplikasi | File Utama | Layar / Tampilan |
|---|---|---|---|
| **Job 1: Pengenalan Flutter** | Struktur folder `lib/` modular (`config/`, `models/`, `services/`, `providers/`, `utils/`, `widgets/`, `screens/`), aset lokal, dan dokumentasi `README.md` | `lib/main.dart`, `pubspec.yaml`, `README.md` | Seluruh aplikasi |
| **Job 2: Dasar Dart** | Null safety (`?`, `??`, `?.`), struktur data `List` & `Map` (`Map<String, int>` statistik & kategori), fungsi bantu terpisah | `lib/utils/book_helpers.dart`, `lib/utils/date_formatter.dart`, `lib/utils/validators.dart` | Beranda, Detail Buku, Pengaturan |
| **Job 3: OOP & Asynchronous Dart** | Class model dengan constructor, `fromJson`, `fromMap`, `toMap`, `copyWith`; operasi `Future` memakai `async/await` dan `try-catch` | `lib/models/book_model.dart`, `lib/models/api_book_model.dart`, `lib/models/user_profile_model.dart`, `lib/services/*` | Semua halaman yang memuat & menyimpan data |
| **Job 4: Widget Flutter** | `MaterialApp`, `Scaffold`, `AppBar`, gabungan `StatelessWidget` & `StatefulWidget`, `Text`, `Image.asset`, `Image.network`, dan berbagai tombol | `lib/main.dart`, `lib/widgets/book_cover_image.dart`, `lib/screens/home_screen.dart` | Beranda, Login, Detail Buku |
| **Job 5: Layout Dasar** | Penyusunan halaman memakai `Row`, `Column`, `Container`, `Padding`, `Stack`, dan `Expanded` | `lib/screens/book_detail_screen.dart`, `lib/widgets/book_card.dart`, `lib/widgets/stat_summary_card.dart` | Detail Buku, Beranda |
| **Job 6: Layout Responsif & Reusable Widget** | `ListView.builder` & `GridView.builder`, 6 custom widget dipakai ulang (`BookCard`, `BookCoverImage`, `StatusBadge`, `StatSummaryCard`, `EmptyStateView`, `AppDrawer`), penyesuaian `MediaQuery` & `SafeArea` | `lib/widgets/*`, `lib/screens/home_screen.dart`, `lib/screens/login_screen.dart` | Beranda (List/Grid), Login, Pencarian API |
| **Job 7: Form, Input, & Validasi** | `Form`, `GlobalKey<FormState>`, `TextFormField`, `DropdownButtonFormField`, `SwitchListTile`, `AlertDialog`, `SnackBar`, dan validasi input | `lib/screens/book_form_screen.dart`, `lib/screens/login_screen.dart`, `lib/screens/register_screen.dart`, `lib/utils/validators.dart` | Tambah/Ubah Buku, Login, Registrasi, Dialog Pinjam |
| **Job 8: Navigasi Multi-Halaman** | 8 layar (termasuk Login & Registrasi), named routes (`AppRoutes`), pengiriman argumen (`BookFormArgs`, `bookId`), pengembalian data (`Navigator.pop(context, data)`), serta `Drawer` | `lib/config/app_routes.dart`, `lib/main.dart`, `lib/widgets/app_drawer.dart`, `lib/screens/*` | Semua halaman & Drawer |
| **Job 9: State Management** | `ChangeNotifier` dan `MultiProvider` (`AuthProvider`, `BookProvider`, `SettingsProvider`) lintas halaman | `lib/providers/auth_provider.dart`, `lib/providers/book_provider.dart`, `lib/providers/settings_provider.dart` | Lintas seluruh halaman |
| **Job 10: Penyimpanan Data Lokal** | `SharedPreferences` untuk tema gelap, tampilan Grid/List, urutan default, dan nama perpustakaan; `SQLite` (`sqflite`) untuk penyimpanan & cache data buku | `lib/services/preferences_service.dart`, `lib/services/local_db_service.dart` | Pengaturan, Beranda (persisten saat app ditutup) |
| **Job 11 & Layanan Cloud: Integrasi REST API** | REST API Google Books (+ fallback Open Library) via `http`, HTTPS, `timeout`, `ApiBookMetadata.fromJson`, `FutureBuilder` dengan state loading & error, konfigurasi terpusat | `lib/config/api_config.dart`, `lib/services/book_api_service.dart`, `lib/screens/api_search_screen.dart` | Cari Metadata Buku (API), Form Tambah Buku |
| **Job 12: Autentikasi & Firebase** | Registrasi, login, logout via `firebase_auth`; profil (`users/{uid}`) dan CRUD katalog (`users/{uid}/books/{bookId}`) di `cloud_firestore` | `lib/services/firebase_bootstrap.dart`, `lib/services/auth_service.dart`, `lib/services/firestore_book_service.dart`, `lib/firebase_options.dart` | Login, Registrasi, Beranda, Profil & Pengaturan |

---

## Persiapan Sebelum Pengumpulan ZIP

1. Ambil tangkapan layar tiap halaman utama (Login, Registrasi, Beranda List/Grid, Detail Buku, Tambah/Ubah Buku, Pencarian API, Pengaturan/Profil) dan simpan di folder `screenshots/`.
2. Jalankan perintah berikut sebelum mengompres folder menjadi `TIN6145_ProyekAkhir_Kelompok<N>_PustakaMini.zip`:
   ```bash
   flutter clean
   ```
3. Pastikan folder `build/` dan `.dart_tool/` tidak ikut masuk ke dalam file ZIP.

---

## Daftar Sumber Luar & Referensi

- Dokumentasi Resmi Flutter: https://docs.flutter.dev/
- Dokumentasi Provider (State Management): https://pub.dev/packages/provider
- Dokumentasi sqflite (SQLite untuk Flutter): https://pub.dev/packages/sqflite
- Dokumentasi shared_preferences: https://pub.dev/packages/shared_preferences
- Dokumentasi package http: https://pub.dev/packages/http
- Dokumentasi FlutterFire (Firebase Auth & Cloud Firestore): https://firebase.flutter.dev/
- Google Books API v1 Documentation: https://developers.google.com/books/docs/v1/using
- Open Library Search API Documentation: https://openlibrary.org/dev/docs/api/search
