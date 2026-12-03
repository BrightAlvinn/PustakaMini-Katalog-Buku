/// Model data utama buku dalam katalog PustakaMini (Job 3: OOP & Dart null safety).
class Book {
  final String id;
  final String ownerId;
  final String title;
  final String author;
  final String category;
  final String? isbn;
  final String? publisher;
  final int? publishedYear;
  final String? coverUrl;
  final String? description;
  final String? shelfLocation;
  final bool isBorrowed;
  final String? borrowerName;
  final DateTime? borrowedAt;
  final bool isFavorite;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Book({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.author,
    required this.category,
    this.isbn,
    this.publisher,
    this.publishedYear,
    this.coverUrl,
    this.description,
    this.shelfLocation,
    this.isBorrowed = false,
    this.borrowerName,
    this.borrowedAt,
    this.isFavorite = false,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Membuat salinan [Book] dengan sebagian field diperbarui.
  Book copyWith({
    String? id,
    String? ownerId,
    String? title,
    String? author,
    String? category,
    String? isbn,
    String? publisher,
    int? publishedYear,
    String? coverUrl,
    String? description,
    String? shelfLocation,
    bool? isBorrowed,
    String? borrowerName,
    bool clearBorrower = false,
    DateTime? borrowedAt,
    bool? isFavorite,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Book(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      title: title ?? this.title,
      author: author ?? this.author,
      category: category ?? this.category,
      isbn: isbn ?? this.isbn,
      publisher: publisher ?? this.publisher,
      publishedYear: publishedYear ?? this.publishedYear,
      coverUrl: coverUrl ?? this.coverUrl,
      description: description ?? this.description,
      shelfLocation: shelfLocation ?? this.shelfLocation,
      isBorrowed: isBorrowed ?? this.isBorrowed,
      borrowerName: clearBorrower ? null : (borrowerName ?? this.borrowerName),
      borrowedAt: clearBorrower ? null : (borrowedAt ?? this.borrowedAt),
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Konversi ke Map untuk penyimpanan SQLite (boolean disimpan sebagai 0/1).
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ownerId': ownerId,
      'title': title,
      'author': author,
      'category': category,
      'isbn': isbn,
      'publisher': publisher,
      'publishedYear': publishedYear,
      'coverUrl': coverUrl,
      'description': description,
      'shelfLocation': shelfLocation,
      'isBorrowed': isBorrowed ? 1 : 0,
      'borrowerName': borrowerName,
      'borrowedAt': borrowedAt?.toIso8601String(),
      'isFavorite': isFavorite ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// Konversi ke Map untuk Cloud Firestore (boolean dan string ISO).
  Map<String, dynamic> toFirestoreMap() {
    return {
      'id': id,
      'ownerId': ownerId,
      'title': title,
      'author': author,
      'category': category,
      'isbn': isbn,
      'publisher': publisher,
      'publishedYear': publishedYear,
      'coverUrl': coverUrl,
      'description': description,
      'shelfLocation': shelfLocation,
      'isBorrowed': isBorrowed,
      'borrowerName': borrowerName,
      'borrowedAt': borrowedAt?.toIso8601String(),
      'isFavorite': isFavorite,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// Parsing dari SQLite Map maupun JSON/Firestore Map.
  factory Book.fromMap(Map<String, dynamic> map) {
    return Book(
      id: (map['id'] ?? '').toString(),
      ownerId: (map['ownerId'] ?? 'local_demo').toString(),
      title: (map['title'] ?? 'Tanpa Judul').toString(),
      author: (map['author'] ?? 'Penulis Tidak Diketahui').toString(),
      category: (map['category'] ?? 'Umum').toString(),
      isbn: _cleanString(map['isbn']),
      publisher: _cleanString(map['publisher']),
      publishedYear: _parseInt(map['publishedYear']),
      coverUrl: _cleanString(map['coverUrl']),
      description: _cleanString(map['description']),
      shelfLocation: _cleanString(map['shelfLocation']),
      isBorrowed: _parseBool(map['isBorrowed']),
      borrowerName: _cleanString(map['borrowerName']),
      borrowedAt: _parseDate(map['borrowedAt']),
      isFavorite: _parseBool(map['isFavorite']),
      createdAt: _parseDate(map['createdAt']) ?? DateTime.now(),
      updatedAt: _parseDate(map['updatedAt']) ?? DateTime.now(),
    );
  }

  /// Alias `fromJson` untuk kompatibilitas JSON serialisasi.
  factory Book.fromJson(Map<String, dynamic> json) => Book.fromMap(json);

  static String? _cleanString(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  static bool _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is String) return value.toLowerCase() == 'true' || value == '1';
    return false;
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString());
  }
}
