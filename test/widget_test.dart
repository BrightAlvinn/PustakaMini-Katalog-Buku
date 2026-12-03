import 'package:flutter_test/flutter_test.dart';

import 'package:pustaka_mini/models/api_book_model.dart';
import 'package:pustaka_mini/models/book_model.dart';
import 'package:pustaka_mini/utils/book_helpers.dart';
import 'package:pustaka_mini/utils/validators.dart';

void main() {
  group('Book model serialization', () {
    test('toMap and fromMap preserve all fields', () {
      final now = DateTime(2026, 12, 4);
      final book = Book(
        id: 'bk_1',
        ownerId: 'uid_1',
        title: 'Clean Code',
        author: 'Robert C. Martin',
        category: 'Teknologi',
        isbn: '9780132350884',
        publisher: 'Prentice Hall',
        publishedYear: 2008,
        shelfLocation: 'Rak B-01',
        isBorrowed: true,
        borrowerName: 'Ani',
        borrowedAt: now,
        isFavorite: true,
        createdAt: now,
        updatedAt: now,
      );

      final restored = Book.fromMap(book.toMap());
      expect(restored.id, book.id);
      expect(restored.title, book.title);
      expect(restored.author, book.author);
      expect(restored.isBorrowed, true);
      expect(restored.borrowerName, 'Ani');
      expect(restored.isFavorite, true);
    });
  });

  group('ApiBookMetadata.fromJson', () {
    test('parses Google Books JSON and upgrades http cover URL to https', () {
      final json = {
        'id': 'vol_123',
        'volumeInfo': {
          'title': 'Flutter in Action',
          'authors': ['Eric Windmill'],
          'publisher': 'Manning',
          'publishedDate': '2020-01-15',
          'categories': ['Computers'],
          'industryIdentifiers': [
            {'type': 'ISBN_13', 'identifier': '9781617296147'},
          ],
          'imageLinks': {
            'thumbnail': 'http://books.google.com/cover.jpg',
          },
        },
      };

      final parsed = ApiBookMetadata.fromJson(json);
      expect(parsed.title, 'Flutter in Action');
      expect(parsed.author, 'Eric Windmill');
      expect(parsed.publishedYear, 2020);
      expect(parsed.isbn, '9781617296147');
      expect(parsed.coverUrl, 'https://books.google.com/cover.jpg');
    });
  });

  group('BookHelpers & AppValidators', () {
    test('filters and calculates catalog stats accurately', () {
      final books = BookHelpers.createStarterBooks('u1');
      final stats = BookHelpers.calculateStats(books);

      expect(stats['total'], 3);
      expect(stats['borrowed'], 1);
      expect(stats['favorite'], 2);

      final borrowed = BookHelpers.filterAndSortBooks(
        books: books,
        filter: BookFilter.dipinjam,
      );
      expect(borrowed.length, 1);
      expect(borrowed.first.title, 'Clean Code');
    });

    test('validates email, password, and year', () {
      expect(AppValidators.email('user@kampus.ac.id'), isNull);
      expect(AppValidators.email('bukan-email'), isNotNull);
      expect(AppValidators.password('123456'), isNull);
      expect(AppValidators.password('123'), isNotNull);
      expect(AppValidators.publishedYear('2024'), isNull);
      expect(AppValidators.publishedYear('1200'), isNotNull);
    });
  });
}
