import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/app_routes.dart';
import '../models/api_book_model.dart';
import '../models/book_model.dart';
import '../providers/book_provider.dart';
import '../utils/book_helpers.dart';
import '../utils/validators.dart';
import '../widgets/book_cover_image.dart';

/// Argumen pengiriman data ke halaman form buku (Job 8: pengiriman data antarhalaman).
class BookFormArgs {
  final Book? existingBook;
  final ApiBookMetadata? prefillApiBook;

  const BookFormArgs({this.existingBook, this.prefillApiBook});
}

/// Halaman Form Tambah & Ubah Buku dengan validasi dan integrasi API (Job 7, 8, 9, 10, 12).
class BookFormScreen extends StatefulWidget {
  final BookFormArgs? args;

  const BookFormScreen({super.key, this.args});

  @override
  State<BookFormScreen> createState() => _BookFormScreenState();
}

class _BookFormScreenState extends State<BookFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _authorController;
  late final TextEditingController _publisherController;
  late final TextEditingController _yearController;
  late final TextEditingController _isbnController;
  late final TextEditingController _shelfController;
  late final TextEditingController _coverUrlController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _borrowerController;

  late String _selectedCategory;
  bool _isFavorite = false;
  bool _isBorrowed = false;
  bool _isSaving = false;

  Book? get _existingBook => widget.args?.existingBook;
  bool get _isEditMode => _existingBook != null;

  @override
  void initState() {
    super.initState();
    final book = _existingBook;
    final apiBook = widget.args?.prefillApiBook;

    _titleController =
        TextEditingController(text: book?.title ?? apiBook?.title ?? '');
    _authorController =
        TextEditingController(text: book?.author ?? apiBook?.author ?? '');
    _publisherController = TextEditingController(
        text: book?.publisher ?? apiBook?.publisher ?? '');
    _yearController = TextEditingController(
      text: (book?.publishedYear ?? apiBook?.publishedYear)?.toString() ?? '',
    );
    _isbnController =
        TextEditingController(text: book?.isbn ?? apiBook?.isbn ?? '');
    _shelfController = TextEditingController(text: book?.shelfLocation ?? '');
    _coverUrlController =
        TextEditingController(text: book?.coverUrl ?? apiBook?.coverUrl ?? '');
    _descriptionController = TextEditingController(
      text: book?.description ?? apiBook?.description ?? '',
    );
    _borrowerController =
        TextEditingController(text: book?.borrowerName ?? '');

    final initialCat = book?.category ??
        BookHelpers.normalizeCategory(apiBook?.category);
    _selectedCategory = BookHelpers.defaultCategories.contains(initialCat)
        ? initialCat
        : 'Umum';
    _isFavorite = book?.isFavorite ?? false;
    _isBorrowed = book?.isBorrowed ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _publisherController.dispose();
    _yearController.dispose();
    _isbnController.dispose();
    _shelfController.dispose();
    _coverUrlController.dispose();
    _descriptionController.dispose();
    _borrowerController.dispose();
    super.dispose();
  }

  /// Navigasi ke halaman REST API dan menerima pengembalian [ApiBookMetadata] (Job 8 & 11).
  Future<void> _fetchMetadataFromApi() async {
    final selected = await Navigator.pushNamed(
      context,
      AppRoutes.apiSearch,
      arguments: true,
    );

    if (!mounted || selected is! ApiBookMetadata) return;

    setState(() {
      _titleController.text = selected.title;
      _authorController.text = selected.author;
      if (selected.publisher != null) {
        _publisherController.text = selected.publisher!;
      }
      if (selected.publishedYear != null) {
        _yearController.text = selected.publishedYear.toString();
      }
      if (selected.isbn != null) {
        _isbnController.text = selected.isbn!;
      }
      if (selected.coverUrl != null) {
        _coverUrlController.text = selected.coverUrl!;
      }
      if (selected.description != null) {
        _descriptionController.text = selected.description!;
      }
      _selectedCategory = BookHelpers.normalizeCategory(selected.category);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Metadata "${selected.title}" dimuat dari ${selected.source}.'),
      ),
    );
  }

  Future<void> _saveBook() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final bookProvider = context.read<BookProvider>();
      final parsedYear = int.tryParse(_yearController.text.trim());
      Book savedBook;

      if (_isEditMode) {
        final existing = _existingBook!;
        savedBook = await bookProvider.updateBook(
          existing.copyWith(
            title: _titleController.text.trim(),
            author: _authorController.text.trim(),
            category: _selectedCategory,
            isbn: _isbnController.text.trim(),
            publisher: _publisherController.text.trim(),
            publishedYear: parsedYear,
            coverUrl: _coverUrlController.text.trim(),
            description: _descriptionController.text.trim(),
            shelfLocation: _shelfController.text.trim(),
            isFavorite: _isFavorite,
            isBorrowed: _isBorrowed,
            borrowerName: _isBorrowed ? _borrowerController.text.trim() : null,
            borrowedAt: _isBorrowed
                ? (existing.borrowedAt ?? DateTime.now())
                : null,
            clearBorrower: !_isBorrowed,
          ),
        );
      } else {
        savedBook = await bookProvider.addBook(
          title: _titleController.text,
          author: _authorController.text,
          category: _selectedCategory,
          isbn: _isbnController.text,
          publisher: _publisherController.text,
          publishedYear: parsedYear,
          coverUrl: _coverUrlController.text,
          description: _descriptionController.text,
          shelfLocation: _shelfController.text,
          isFavorite: _isFavorite,
          isBorrowed: _isBorrowed,
          borrowerName: _isBorrowed ? _borrowerController.text : null,
        );
      }

      if (!mounted) return;
      // Pengembalian data buku tersimpan ke halaman sebelumnya (Job 8).
      Navigator.pop(context, savedBook);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan buku: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Ubah Data Buku' : 'Tambah Buku Baru'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Tombol isi otomatis dari REST API
                OutlinedButton.icon(
                  onPressed: _fetchMetadataFromApi,
                  icon: const Icon(Icons.travel_explore_rounded),
                  label: const Text('Isi Otomatis Metadata dari REST API'),
                ),
                const SizedBox(height: 16),

                // Pratinjau sampul + Judul & Penulis
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            BookCoverImage(
                              coverUrl: _coverUrlController.text,
                              width: 78,
                              height: 112,
                              borderRadius: 10,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Pratinjau Sampul',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Gunakan pencarian API untuk mengisi URL sampul otomatis atau masukkan tautan gambar HTTPS.',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _titleController,
                          textCapitalization: TextCapitalization.words,
                          validator: (v) =>
                              AppValidators.requiredField(v, 'Judul buku'),
                          decoration: const InputDecoration(
                            labelText: 'Judul Buku *',
                            prefixIcon: Icon(Icons.book_outlined),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _authorController,
                          textCapitalization: TextCapitalization.words,
                          validator: (v) =>
                              AppValidators.requiredField(v, 'Penulis'),
                          decoration: const InputDecoration(
                            labelText: 'Penulis *',
                            prefixIcon: Icon(Icons.person_outline_rounded),
                          ),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedCategory,
                          decoration: const InputDecoration(
                            labelText: 'Kategori',
                            prefixIcon: Icon(Icons.category_outlined),
                          ),
                          items: BookHelpers.defaultCategories
                              .map(
                                (cat) => DropdownMenuItem<String>(
                                  value: cat,
                                  child: Text(cat),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _selectedCategory = value);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Detail Tambahan
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Detail Tambahan',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: TextFormField(
                                controller: _publisherController,
                                textCapitalization: TextCapitalization.words,
                                decoration: const InputDecoration(
                                  labelText: 'Penerbit',
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 2,
                              child: TextFormField(
                                controller: _yearController,
                                keyboardType: TextInputType.number,
                                validator: AppValidators.publishedYear,
                                decoration: const InputDecoration(
                                  labelText: 'Tahun',
                                  hintText: '2024',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _isbnController,
                                decoration: const InputDecoration(
                                  labelText: 'ISBN',
                                  hintText: '978...',
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextFormField(
                                controller: _shelfController,
                                decoration: const InputDecoration(
                                  labelText: 'Lokasi Rak',
                                  hintText: 'Rak A-01',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _coverUrlController,
                          keyboardType: TextInputType.url,
                          validator: AppValidators.optionalUrl,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'URL Sampul (HTTPS)',
                            hintText: 'https://...',
                            prefixIcon: Icon(Icons.image_outlined),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _descriptionController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Deskripsi / Catatan',
                            alignLabelWithHint: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Status Favorit & Peminjaman
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: const Text('Tandai sebagai Buku Favorit'),
                        secondary: const Icon(Icons.favorite_outline_rounded),
                        value: _isFavorite,
                        onChanged: (v) => setState(() => _isFavorite = v),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        title: const Text('Buku Sedang Dipinjam'),
                        secondary: const Icon(Icons.schedule_rounded),
                        value: _isBorrowed,
                        onChanged: (v) => setState(() => _isBorrowed = v),
                      ),
                      if (_isBorrowed)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          child: TextFormField(
                            controller: _borrowerController,
                            textCapitalization: TextCapitalization.words,
                            validator: (v) => _isBorrowed
                                ? AppValidators.requiredField(
                                    v,
                                    'Nama peminjam',
                                  )
                                : null,
                            decoration: const InputDecoration(
                              labelText: 'Nama Peminjam *',
                              prefixIcon: Icon(Icons.person_pin_outlined),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _isSaving ? null : _saveBook,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(
                    _isEditMode ? 'Simpan Perubahan' : 'Simpan ke Katalog',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
