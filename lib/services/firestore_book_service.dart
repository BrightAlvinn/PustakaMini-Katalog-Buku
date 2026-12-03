import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/book_model.dart';
import 'firebase_bootstrap.dart';

/// Layanan CRUD katalog buku pada Cloud Firestore (`users/{uid}/books/{bookId}`) (Job 12).
class FirestoreBookService {
  CollectionReference<Map<String, dynamic>>? _booksCollection(String ownerId) {
    if (!FirebaseBootstrap.isReady) return null;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(ownerId)
        .collection('books');
  }

  /// Mengambil seluruh buku milik pengguna dari Cloud Firestore.
  Future<List<Book>> fetchBooks(String ownerId) async {
    final collection = _booksCollection(ownerId);
    if (collection == null) return [];

    final snapshot =
        await collection.orderBy('createdAt', descending: true).get();

    return snapshot.docs.map((doc) {
      final data = Map<String, dynamic>.from(doc.data());
      data['id'] = doc.id;
      data['ownerId'] = ownerId;
      return Book.fromMap(data);
    }).toList();
  }

  /// Menambah atau memperbarui dokumen buku di Cloud Firestore.
  Future<void> saveBook(Book book) async {
    final collection = _booksCollection(book.ownerId);
    if (collection == null) return;
    await collection
        .doc(book.id)
        .set(book.toFirestoreMap(), SetOptions(merge: true));
  }

  /// Menghapus dokumen buku dari Cloud Firestore.
  Future<void> deleteBook(String ownerId, String bookId) async {
    final collection = _booksCollection(ownerId);
    if (collection == null) return;
    await collection.doc(bookId).delete();
  }
}
