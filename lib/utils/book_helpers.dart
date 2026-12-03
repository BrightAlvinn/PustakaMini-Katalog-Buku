import '../models/book_model.dart';

/// Filter utama yang tersedia di halaman katalog.
enum BookFilter {
  semua('Semua'),
  tersedia('Tersedia'),
  dipinjam('Dipinjam'),
  favorit('Favorit');

  final String label;
  const BookFilter(this.label);
}

/// Pilihan urutan daftar buku (disimpan di SharedPreferences).
enum BookSortOrder {
  terbaru('terbaru', 'Terbaru Ditambahkan'),
  judulAsc('judul_asc', 'Judul (A-Z)'),
  penulisAsc('penulis_asc', 'Penulis (A-Z)'),
  tahunDesc('tahun_desc', 'Tahun Terbit Terbaru');

  final String key;
  final String label;
  const BookSortOrder(this.key, this.label);

  static BookSortOrder fromKey(String? key) {
    for (final order in BookSortOrder.values) {
      if (order.key == key) return order;
    }
    return BookSortOrder.terbaru;
  }
}

/// Fungsi bantu terpisah menggunakan List, Map, dan null safety (Job 2: Dasar Dart).
class BookHelpers {
  BookHelpers._();

  /// Daftar kategori buku baku untuk dropdown dan chip filter.
  static const List<String> defaultCategories = [
    'Fiksi',
    'Teknologi',
    'Sains',
    'Sejarah',
    'Pengembangan Diri',
    'Bisnis',
    'Pendidikan',
    'Agama',
    'Komik',
    'Umum',
  ];

  /// Mencocokkan kategori bebas dari REST API ke kategori standar terdekat.
  static String normalizeCategory(String? rawCategory) {
    if (rawCategory == null || rawCategory.trim().isEmpty) return 'Umum';
    final lower = rawCategory.toLowerCase();

    final Map<String, List<String>> keywordMap = {
      'Teknologi': ['computer', 'program', 'software', 'tech', 'coding', 'flutter', 'dart'],
      'Fiksi': ['fiction', 'novel', 'fantasy', 'romance', 'thriller', 'sastra'],
      'Sains': ['science', 'physics', 'biology', 'math', 'astronomy', 'sains'],
      'Sejarah': ['history', 'biography', 'sejarah', 'biografi'],
      'Pengembangan Diri': ['self-help', 'psychology', 'motivation', 'habit', 'produktivitas'],
      'Bisnis': ['business', 'economics', 'finance', 'management', 'bisnis'],
      'Pendidikan': ['education', 'study', 'textbook', 'reference', 'pendidikan'],
      'Agama': ['religion', 'islam', 'spiritual', 'agama'],
      'Komik': ['comics', 'graphic', 'manga', 'komik'],
    };

    for (final entry in keywordMap.entries) {
      if (entry.value.any((keyword) => lower.contains(keyword))) {
        return entry.key;
      }
    }

    for (final cat in defaultCategories) {
      if (cat.toLowerCase() == lower) return cat;
    }
    return 'Umum';
  }

  /// Menyaring dan mengurutkan daftar buku berdasarkan kata kunci, filter, kategori, dan urutan.
  static List<Book> filterAndSortBooks({
    required List<Book> books,
    String query = '',
    BookFilter filter = BookFilter.semua,
    String? selectedCategory,
    BookSortOrder sortOrder = BookSortOrder.terbaru,
  }) {
    final normalizedQuery = query.trim().toLowerCase();

    final filtered = books.where((book) {
      // 1. Filter status/favorit
      switch (filter) {
        case BookFilter.tersedia:
          if (book.isBorrowed) return false;
          break;
        case BookFilter.dipinjam:
          if (!book.isBorrowed) return false;
          break;
        case BookFilter.favorit:
          if (!book.isFavorite) return false;
          break;
        case BookFilter.semua:
          break;
      }

      // 2. Filter kategori (jika dipilih selain 'Semua')
      if (selectedCategory != null &&
          selectedCategory.isNotEmpty &&
          selectedCategory != 'Semua' &&
          book.category.toLowerCase() != selectedCategory.toLowerCase()) {
        return false;
      }

      // 3. Filter pencarian teks (judul, penulis, ISBN, kategori, peminjam)
      if (normalizedQuery.isNotEmpty) {
        final searchable = [
          book.title,
          book.author,
          book.category,
          book.isbn ?? '',
          book.publisher ?? '',
          book.borrowerName ?? '',
        ].join(' ').toLowerCase();
        if (!searchable.contains(normalizedQuery)) return false;
      }

      return true;
    }).toList();

    // 4. Pengurutan
    filtered.sort((a, b) {
      switch (sortOrder) {
        case BookSortOrder.judulAsc:
          return a.title.toLowerCase().compareTo(b.title.toLowerCase());
        case BookSortOrder.penulisAsc:
          return a.author.toLowerCase().compareTo(b.author.toLowerCase());
        case BookSortOrder.tahunDesc:
          return (b.publishedYear ?? 0).compareTo(a.publishedYear ?? 0);
        case BookSortOrder.terbaru:
          return b.createdAt.compareTo(a.createdAt);
      }
    });

    return filtered;
  }

  /// Menghitung ringkasan statistik katalog ke dalam struktur `Map<String, int>`.
  static Map<String, int> calculateStats(List<Book> books) {
    int borrowed = 0;
    int favorite = 0;
    for (final book in books) {
      if (book.isBorrowed) borrowed++;
      if (book.isFavorite) favorite++;
    }
    return {
      'total': books.length,
      'available': books.length - borrowed,
      'borrowed': borrowed,
      'favorite': favorite,
    };
  }

  /// Menghitung jumlah buku per kategori dalam bentuk `Map<String, int>`.
  static Map<String, int> countByCategory(List<Book> books) {
    final Map<String, int> counts = {};
    for (final book in books) {
      counts[book.category] = (counts[book.category] ?? 0) + 1;
    }
    return counts;
  }

  /// Data contoh awal agar perpustakaan baru langsung memiliki referensi uji.
  static List<Book> createStarterBooks(String ownerId) {
    final now = DateTime.now();
    return [
      Book(
        id: 'starter_1',
        ownerId: ownerId,
        title: 'Laskar Pelangi',
        author: 'Andrea Hirata',
        category: 'Fiksi',
        isbn: '9789793062792',
        publisher: 'Bentang Pustaka',
        publishedYear: 2005,
        shelfLocation: 'Rak A-01',
        description:
            'Kisah inspiratif sepuluh anak Belitung yang berjuang meraih pendidikan di tengah keterbatasan.',
        isFavorite: true,
        isBorrowed: false,
        createdAt: now.subtract(const Duration(days: 5)),
        updatedAt: now.subtract(const Duration(days: 5)),
      ),
      Book(
        id: 'starter_2',
        ownerId: ownerId,
        title: 'Clean Code',
        author: 'Robert C. Martin',
        category: 'Teknologi',
        isbn: '9780132350884',
        publisher: 'Prentice Hall',
        publishedYear: 2008,
        shelfLocation: 'Rak B-03',
        description:
            'Panduan praktis menulis kode perangkat lunak yang bersih, mudah dibaca, dan mudah dirawat.',
        isFavorite: true,
        isBorrowed: true,
        borrowerName: 'Raka Pratama',
        borrowedAt: now.subtract(const Duration(days: 2)),
        createdAt: now.subtract(const Duration(days: 4)),
        updatedAt: now.subtract(const Duration(days: 2)),
      ),
      Book(
        id: 'starter_3',
        ownerId: ownerId,
        title: 'Atomic Habits',
        author: 'James Clear',
        category: 'Pengembangan Diri',
        isbn: '9780735211292',
        publisher: 'Avery',
        publishedYear: 2018,
        shelfLocation: 'Rak C-02',
        description:
            'Perubahan kecil yang menghasilkan dampak besar melalui pembangunan sistem kebiasaan harian.',
        isFavorite: false,
        isBorrowed: false,
        createdAt: now.subtract(const Duration(days: 3)),
        updatedAt: now.subtract(const Duration(days: 3)),
      ),
    ];
  }
}
