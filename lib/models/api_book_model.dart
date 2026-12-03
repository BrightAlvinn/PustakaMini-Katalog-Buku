/// Model metadata buku hasil pencarian dari REST API (Job 3 & Job 11).
class ApiBookMetadata {
  final String externalId;
  final String title;
  final String author;
  final String? publisher;
  final int? publishedYear;
  final String? isbn;
  final String? coverUrl;
  final String? description;
  final String category;
  final String source;

  const ApiBookMetadata({
    required this.externalId,
    required this.title,
    required this.author,
    this.publisher,
    this.publishedYear,
    this.isbn,
    this.coverUrl,
    this.description,
    this.category = 'Umum',
    this.source = 'Google Books',
  });

  /// Factory `fromJson` untuk parsing respons Google Books API.
  factory ApiBookMetadata.fromJson(Map<String, dynamic> json) {
    final volumeInfo =
        (json['volumeInfo'] as Map<String, dynamic>?) ?? <String, dynamic>{};

    final authorsRaw = volumeInfo['authors'] as List<dynamic>?;
    final author = (authorsRaw != null && authorsRaw.isNotEmpty)
        ? authorsRaw.map((e) => e.toString()).join(', ')
        : 'Penulis Tidak Diketahui';

    final categoriesRaw = volumeInfo['categories'] as List<dynamic>?;
    final category = (categoriesRaw != null && categoriesRaw.isNotEmpty)
        ? categoriesRaw.first.toString()
        : 'Umum';

    final publishedDate = volumeInfo['publishedDate']?.toString();
    int? publishedYear;
    if (publishedDate != null && publishedDate.length >= 4) {
      publishedYear = int.tryParse(publishedDate.substring(0, 4));
    }

    String? isbn;
    final identifiers = volumeInfo['industryIdentifiers'] as List<dynamic>?;
    if (identifiers != null) {
      for (final item in identifiers) {
        if (item is Map<String, dynamic>) {
          final type = item['type']?.toString() ?? '';
          final idVal = item['identifier']?.toString();
          if (type == 'ISBN_13' && idVal != null && idVal.isNotEmpty) {
            isbn = idVal;
            break;
          }
          isbn ??= idVal;
        }
      }
    }

    final imageLinks = volumeInfo['imageLinks'] as Map<String, dynamic>?;
    String? rawCover =
        (imageLinks?['thumbnail'] ?? imageLinks?['smallThumbnail'])?.toString();
    // Paksa HTTPS agar aman dan tidak diblokir cleartext traffic Android.
    if (rawCover != null && rawCover.startsWith('http://')) {
      rawCover = rawCover.replaceFirst('http://', 'https://');
    }

    return ApiBookMetadata(
      externalId: (json['id'] ?? '').toString(),
      title: (volumeInfo['title'] ?? 'Tanpa Judul').toString(),
      author: author,
      publisher: volumeInfo['publisher']?.toString(),
      publishedYear: publishedYear,
      isbn: isbn,
      coverUrl: rawCover,
      description: volumeInfo['description']?.toString(),
      category: category,
      source: 'Google Books API',
    );
  }

  /// Factory `fromOpenLibraryJson` untuk parsing fallback Open Library API.
  factory ApiBookMetadata.fromOpenLibraryJson(Map<String, dynamic> json) {
    final authorsRaw = json['author_name'] as List<dynamic>?;
    final author = (authorsRaw != null && authorsRaw.isNotEmpty)
        ? authorsRaw.take(2).map((e) => e.toString()).join(', ')
        : 'Penulis Tidak Diketahui';

    final publishersRaw = json['publisher'] as List<dynamic>?;
    final publisher = (publishersRaw != null && publishersRaw.isNotEmpty)
        ? publishersRaw.first.toString()
        : null;

    final isbnRaw = json['isbn'] as List<dynamic>?;
    final isbn = (isbnRaw != null && isbnRaw.isNotEmpty)
        ? isbnRaw.first.toString()
        : null;

    final coverId = json['cover_i'];
    final coverUrl = coverId != null
        ? 'https://covers.openlibrary.org/b/id/$coverId-M.jpg'
        : null;

    final subjectRaw = json['subject'] as List<dynamic>?;
    final category = (subjectRaw != null && subjectRaw.isNotEmpty)
        ? subjectRaw.first.toString()
        : 'Umum';

    return ApiBookMetadata(
      externalId: (json['key'] ?? '').toString(),
      title: (json['title'] ?? 'Tanpa Judul').toString(),
      author: author,
      publisher: publisher,
      publishedYear: json['first_publish_year'] is int
          ? json['first_publish_year'] as int
          : int.tryParse('${json['first_publish_year']}'),
      isbn: isbn,
      coverUrl: coverUrl,
      description: null,
      category: category,
      source: 'Open Library API',
    );
  }
}
