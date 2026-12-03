import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/book_model.dart';

/// Layanan database SQLite lokal menggunakan sqflite (Job 10).
///
/// Menyimpan data utama katalog buku di perangkat sehingga tetap tersedia
/// setelah aplikasi ditutup maupun saat perangkat sedang offline.
class LocalDbService {
  static const String _dbName = 'pustaka_mini.db';
  static const int _dbVersion = 1;
  static const String tableBooks = 'books';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, _dbName);

    return openDatabase(
      fullPath,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $tableBooks (
            id TEXT PRIMARY KEY,
            ownerId TEXT NOT NULL,
            title TEXT NOT NULL,
            author TEXT NOT NULL,
            category TEXT NOT NULL,
            isbn TEXT,
            publisher TEXT,
            publishedYear INTEGER,
            coverUrl TEXT,
            description TEXT,
            shelfLocation TEXT,
            isBorrowed INTEGER NOT NULL DEFAULT 0,
            borrowerName TEXT,
            borrowedAt TEXT,
            isFavorite INTEGER NOT NULL DEFAULT 0,
            createdAt TEXT NOT NULL,
            updatedAt TEXT NOT NULL
          )
        ''');
      },
    );
  }

  /// Mengambil semua buku milik [ownerId] dari SQLite.
  Future<List<Book>> getBooks(String ownerId) async {
    final db = await database;
    final maps = await db.query(
      tableBooks,
      where: 'ownerId = ?',
      whereArgs: [ownerId],
      orderBy: 'createdAt DESC',
    );
    return maps.map((map) => Book.fromMap(map)).toList();
  }

  /// Menyimpan atau memperbarui satu buku di SQLite.
  Future<void> upsertBook(Book book) async {
    final db = await database;
    await db.insert(
      tableBooks,
      book.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Menghapus satu buku dari SQLite.
  Future<void> deleteBook(String id) async {
    final db = await database;
    await db.delete(
      tableBooks,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Menimpa cache lokal milik [ownerId] dengan data terbaru dari Cloud Firestore.
  Future<void> syncCacheForOwner(String ownerId, List<Book> books) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(
        tableBooks,
        where: 'ownerId = ?',
        whereArgs: [ownerId],
      );
      for (final book in books) {
        await txn.insert(
          tableBooks,
          book.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }
}
