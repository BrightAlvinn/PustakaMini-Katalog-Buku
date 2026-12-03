/// Konfigurasi terpusat untuk integrasi REST API (Job 11 & Layanan Cloud).
///
/// Seluruh endpoint menggunakan protokol HTTPS serta batas waktu (timeout).
/// Kunci API Google Books bersifat opsional; isi melalui `--dart-define`
/// atau ganti nilai default jika memakai kuota Google Cloud pribadi.
class ApiConfig {
  ApiConfig._();

  /// Endpoint utama: Google Books API (HTTPS).
  static const String googleBooksBaseUrl =
      'https://www.googleapis.com/books/v1/volumes';

  /// Endpoint cadangan (fallback): Open Library Search API (HTTPS, tanpa kunci).
  static const String openLibrarySearchUrl =
      'https://openlibrary.org/search.json';

  /// Kunci API Google Books.
  /// Disarankan diisi via: flutter run --dart-define=GOOGLE_BOOKS_API_KEY=xxx
  /// Jangan pernah mengunggah kunci rahasia pribadi ke repositori publik.
  static const String googleBooksApiKey = String.fromEnvironment(
    'GOOGLE_BOOKS_API_KEY',
    defaultValue: '',
  );

  /// Batas waktu tunggu permintaan HTTP agar aplikasi tidak menggantung.
  static const Duration requestTimeout = Duration(seconds: 12);

  /// Jumlah maksimum hasil pencarian per permintaan.
  static const int maxResults = 15;
}
