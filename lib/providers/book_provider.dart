import 'package:flutter/foundation.dart';

import '../models/book_model.dart';
import '../services/firebase_bootstrap.dart';
import '../services/firestore_book_service.dart';
import '../services/local_db_service.dart';
import '../utils/book_helpers.dart';

/// Provider state katalog buku lintas halaman (Job 9).
///
/// Menggabungkan penyimpanan lokal SQLite (`LocalDbService`) sebagai cache utama
/// dengan sinkronisasi Cloud Firestore (`FirestoreBookService`).
class BookProvider extends ChangeNotifier {
  final LocalDbService _localDb;
  final FirestoreBookService _firestoreService;

  List<Book> _books = [];
  String _searchQuery = '';
  BookFilter _activeFilter = BookFilter.semua;
  String _selectedCategory = 'Semua';
  bool _isLoading = false;
  bool _isSyncing = false;
  String? _activeOwnerId;
  bool _useCloudSync = false;
  String? _statusMessage;

  BookProvider({
    LocalDbService? localDb,
    FirestoreBookService? firestoreService,
  })  : _localDb = localDb ?? LocalDbService(),
        _firestoreService = firestoreService ?? FirestoreBookService();

  List<Book> get allBooks => List.unmodifiable(_books);
  String get searchQuery => _searchQuery;
  BookFilter get activeFilter => _activeFilter;
  String get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;
  bool get isSyncing => _isSyncing;
  bool get isCloudSyncActive => _useCloudSync && FirebaseBootstrap.isReady;
  String? get statusMessage => _statusMessage;

  Map<String, int> get stats => BookHelpers.calculateStats(_books);
  Map<String, int> get categoryCounts => BookHelpers.countByCategory(_books);

  /// Daftar buku terfilter dan terurut sesuai pengaturan pengguna.
  List<Book> filteredBooks(BookSortOrder sortOrder) {
    return BookHelpers.filterAndSortBooks(
      books: _books,
      query: _searchQuery,
      filter: _activeFilter,
      selectedCategory: _selectedCategory,
      sortOrder: sortOrder,
    );
  }

  /// Mencari buku berdasarkan [id] dari state saat ini.
  Book? findById(String id) {
    for (final book in _books) {
      if (book.id == id) return book;
    }
    return null;
  }

  /// Memuat buku dari cache SQLite lalu menyinkronkan dengan Cloud Firestore jika aktif.
  Future<void> loadBooks({
    required String ownerId,
    required bool useCloudSync,
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _activeOwnerId == ownerId && _books.isNotEmpty) {
      return;
    }

    _activeOwnerId = ownerId;
    _useCloudSync = useCloudSync;
    _isLoading = true;
    _statusMessage = null;
    notifyListeners();

    try {
      // 1. Muat cache lokal dari SQLite terlebih dahulu agar langsung tampil.
      final localBooks = await _localDb.getBooks(ownerId);
      _books = localBooks;

      // Jika katalog benar-benar baru dan mode demo/offline, sediakan buku contoh awal.
      if (_books.isEmpty && !isCloudSyncActive) {
        final starters = BookHelpers.createStarterBooks(ownerId);
        for (final book in starters) {
          await _localDb.upsertBook(book);
        }
        _books = starters;
      }

      notifyListeners();

      // 2. Sinkronisasi dengan Cloud Firestore jika pengguna login dengan Firebase.
      if (isCloudSyncActive) {
        _isSyncing = true;
        notifyListeners();
        try {
          final remoteBooks = await _firestoreService.fetchBooks(ownerId);
          if (remoteBooks.isNotEmpty) {
            _books = remoteBooks;
            await _localDb.syncCacheForOwner(ownerId, remoteBooks);
            _statusMessage = 'Tersinkronisasi dengan Cloud Firestore';
          } else if (_books.isNotEmpty) {
            // Unggah data lokal yang belum ada di cloud.
            for (final book in _books) {
              await _firestoreService.saveBook(book);
            }
            _statusMessage = 'Data lokal disinkronkan ke Cloud Firestore';
          }
        } catch (cloudError) {
          _statusMessage = 'Menampilkan cache lokal (offline)';
          debugPrint('Firestore sync skipped: $cloudError');
        } finally {
          _isSyncing = false;
        }
      }
    } catch (e) {
      _statusMessage = 'Gagal memuat katalog lokal: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Menambah buku baru (CREATE) ke SQLite dan Cloud Firestore.
  Future<Book> addBook({
    required String title,
    required String author,
    required String category,
    String? isbn,
    String? publisher,
    int? publishedYear,
    String? coverUrl,
    String? description,
    String? shelfLocation,
    bool isFavorite = false,
    bool isBorrowed = false,
    String? borrowerName,
    DateTime? borrowedAt,
  }) async {
    final ownerId = _activeOwnerId ?? 'local_demo';
    final now = DateTime.now();
    final newBook = Book(
      id: 'bk_${now.microsecondsSinceEpoch}',
      ownerId: ownerId,
      title: title.trim(),
      author: author.trim(),
      category: category.trim().isEmpty ? 'Umum' : category.trim(),
      isbn: isbn?.trim().isEmpty == true ? null : isbn?.trim(),
      publisher: publisher?.trim().isEmpty == true ? null : publisher?.trim(),
      publishedYear: publishedYear,
      coverUrl: coverUrl?.trim().isEmpty == true ? null : coverUrl?.trim(),
      description:
          description?.trim().isEmpty == true ? null : description?.trim(),
      shelfLocation:
          shelfLocation?.trim().isEmpty == true ? null : shelfLocation?.trim(),
      isFavorite: isFavorite,
      isBorrowed: isBorrowed,
      borrowerName: isBorrowed && borrowerName?.trim().isNotEmpty == true
          ? borrowerName!.trim()
          : null,
      borrowedAt: isBorrowed ? (borrowedAt ?? now) : null,
      createdAt: now,
      updatedAt: now,
    );

    await _localDb.upsertBook(newBook);
    _books = [newBook, ..._books];
    notifyListeners();

    if (isCloudSyncActive) {
      try {
        await _firestoreService.saveBook(newBook);
        _statusMessage = 'Tersimpan di perangkat & Cloud Firestore';
      } catch (e) {
        _statusMessage = 'Tersimpan lokal (menunggu koneksi cloud)';
        debugPrint('Firestore saveBook error: $e');
      }
      notifyListeners();
    }

    return newBook;
  }

  /// Memperbarui data buku (UPDATE) di SQLite dan Cloud Firestore.
  Future<Book> updateBook(Book updatedBook) async {
    final bookToSave = updatedBook.copyWith(updatedAt: DateTime.now());
    await _localDb.upsertBook(bookToSave);

    final index = _books.indexWhere((b) => b.id == bookToSave.id);
    if (index != -1) {
      final copy = List<Book>.from(_books);
      copy[index] = bookToSave;
      _books = copy;
    } else {
      _books = [bookToSave, ..._books];
    }
    notifyListeners();

    if (isCloudSyncActive) {
      try {
        await _firestoreService.saveBook(bookToSave);
      } catch (e) {
        _statusMessage = 'Perubahan disimpan lokal (cloud offline)';
        debugPrint('Firestore updateBook error: $e');
        notifyListeners();
      }
    }

    return bookToSave;
  }

  /// Menghapus buku (DELETE) dari SQLite dan Cloud Firestore.
  Future<void> deleteBook(String bookId) async {
    final ownerId = _activeOwnerId ?? 'local_demo';
    await _localDb.deleteBook(bookId);
    _books = _books.where((b) => b.id != bookId).toList();
    notifyListeners();

    if (isCloudSyncActive) {
      try {
        await _firestoreService.deleteBook(ownerId, bookId);
      } catch (e) {
        debugPrint('Firestore deleteBook error: $e');
      }
    }
  }

  /// Menandai atau menghapus buku dari daftar favorit.
  Future<void> toggleFavorite(Book book) async {
    await updateBook(book.copyWith(isFavorite: !book.isFavorite));
  }

  /// Meminjamkan buku kepada [borrowerName].
  Future<void> markAsBorrowed(Book book, String borrowerName) async {
    await updateBook(
      book.copyWith(
        isBorrowed: true,
        borrowerName: borrowerName.trim(),
        borrowedAt: DateTime.now(),
      ),
    );
  }

  /// Menandai buku telah dikembalikan ke rak.
  Future<void> markAsReturned(Book book) async {
    await updateBook(
      book.copyWith(
        isBorrowed: false,
        clearBorrower: true,
      ),
    );
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setFilter(BookFilter filter) {
    _activeFilter = filter;
    notifyListeners();
  }

  void setSelectedCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void clearSessionData() {
    _books = [];
    _activeOwnerId = null;
    _searchQuery = '';
    _activeFilter = BookFilter.semua;
    _selectedCategory = 'Semua';
    _statusMessage = null;
    notifyListeners();
  }
}
