import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/app_routes.dart';
import '../models/book_model.dart';
import '../providers/book_provider.dart';
import '../utils/date_formatter.dart';
import '../widgets/book_cover_image.dart';
import '../widgets/status_badge.dart';
import 'book_form_screen.dart';

/// Halaman Detail Buku (Job 4, 5, 7, 8, 9).
///
/// Memperlihatkan penggunaan eksplisit Stack, Row, Column, Container, Padding,
/// dan Expanded beserta fitur pinjam/kembali, favorit, ubah, dan hapus.
class BookDetailScreen extends StatelessWidget {
  final String bookId;

  const BookDetailScreen({super.key, required this.bookId});

  Future<void> _showBorrowDialog(BuildContext context, Book book) async {
    final controller = TextEditingController(text: book.borrowerName ?? '');
    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Catat Peminjaman Buku'),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: controller,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nama Peminjam',
                hintText: 'Contoh: Budi Santoso',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Nama peminjam wajib diisi';
                }
                return null;
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('Simpan Pinjam'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      await context.read<BookProvider>().markAsBorrowed(book, controller.text);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Buku dipinjamkan kepada ${controller.text.trim()}.'),
          ),
        );
      }
    }
    controller.dispose();
  }

  Future<void> _confirmReturn(BuildContext context, Book book) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Konfirmasi Pengembalian'),
        content: Text(
          'Tandai buku "${book.title}" sudah dikembalikan oleh ${book.borrowerName ?? 'peminjam'}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Tandai Kembali'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<BookProvider>().markAsReturned(book);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Buku telah ditandai tersedia kembali.')),
        );
      }
    }
  }

  Future<void> _confirmDelete(BuildContext context, Book book) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Buku'),
        content: Text(
          'Yakin ingin menghapus "${book.title}" dari katalog lokal dan cloud?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<BookProvider>().deleteBook(book.id);
      if (context.mounted) {
        Navigator.pop(context, 'Buku "${book.title}" berhasil dihapus.');
      }
    }
  }

  Future<void> _editBook(BuildContext context, Book book) async {
    final result = await Navigator.pushNamed(
      context,
      AppRoutes.bookForm,
      arguments: BookFormArgs(existingBook: book),
    );
    if (result is Book && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Perubahan pada "${result.title}" tersimpan.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookProvider = context.watch<BookProvider>();
    final book = bookProvider.findById(bookId);
    final theme = Theme.of(context);

    if (book == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Buku')),
        body: const Center(child: Text('Buku tidak ditemukan.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Buku'),
        actions: [
          IconButton(
            tooltip: book.isFavorite ? 'Hapus favorit' : 'Tandai favorit',
            onPressed: () => bookProvider.toggleFavorite(book),
            icon: Icon(
              book.isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: book.isFavorite ? Colors.red.shade200 : null,
            ),
          ),
          IconButton(
            tooltip: 'Ubah Buku',
            onPressed: () => _editBook(context, book),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Hapus Buku',
            onPressed: () => _confirmDelete(context, book),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header bertumpuk memakai Stack + Container + Padding + Row + Expanded (Job 5)
              Stack(
                children: [
                  Container(
                    height: 120,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(28),
                        bottomRight: Radius.circular(28),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            BookCoverImage(
                              coverUrl: book.coverUrl,
                              width: 104,
                              height: 150,
                              borderRadius: 12,
                              heroTag: 'book_cover_${book.id}',
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    book.title,
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    book.author,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      book.isBorrowed
                                          ? StatusBadge.borrowed()
                                          : StatusBadge.available(),
                                      StatusBadge(
                                        label: book.category,
                                        backgroundColor: theme
                                            .colorScheme.primaryContainer,
                                        textColor: theme
                                            .colorScheme.onPrimaryContainer,
                                      ),
                                    ],
                                  ),
                                  if (book.shelfLocation != null) ...[
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.location_on_outlined,
                                          size: 16,
                                          color: theme.colorScheme.primary,
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            book.shelfLocation!,
                                            style: theme.textTheme.bodySmall,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // Panel Status Peminjaman
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(
                              book.isBorrowed
                                  ? Icons.assignment_ind_outlined
                                  : Icons.inventory_2_outlined,
                              color: book.isBorrowed
                                  ? Colors.orange.shade800
                                  : Colors.green.shade700,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Status Peminjaman',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        if (book.isBorrowed) ...[
                          Text(
                            'Sedang dipinjam oleh ${book.borrowerName ?? '-'}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tanggal pinjam: ${DateFormatter.formatShort(book.borrowedAt)} (${DateFormatter.borrowedDurationLabel(book.borrowedAt)})',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 14),
                          FilledButton.icon(
                            onPressed: () => _confirmReturn(context, book),
                            icon: const Icon(Icons.assignment_turned_in_outlined),
                            label: const Text('Tandai Sudah Dikembalikan'),
                          ),
                        ] else ...[
                          Text(
                            'Buku tersedia di rak dan dapat dipinjamkan.',
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 14),
                          FilledButton.icon(
                            onPressed: () => _showBorrowDialog(context, book),
                            icon: const Icon(Icons.person_add_alt_1_outlined),
                            label: const Text('Pinjamkan Buku Ini'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),

              // Informasi Metadata Lengkap
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Informasi Buku',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _MetadataRow(
                          label: 'Penerbit',
                          value: book.publisher ?? '-',
                        ),
                        _MetadataRow(
                          label: 'Tahun Terbit',
                          value: book.publishedYear?.toString() ?? '-',
                        ),
                        _MetadataRow(
                          label: 'ISBN',
                          value: book.isbn ?? '-',
                        ),
                        _MetadataRow(
                          label: 'Lokasi Rak',
                          value: book.shelfLocation ?? '-',
                        ),
                        _MetadataRow(
                          label: 'Ditambahkan',
                          value: DateFormatter.formatShort(book.createdAt),
                        ),
                        _MetadataRow(
                          label: 'Terakhir Diubah',
                          value: DateFormatter.formatShort(book.updatedAt),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Deskripsi / Sinopsis
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Deskripsi / Catatan',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          book.description?.isNotEmpty == true
                              ? book.description!
                              : 'Belum ada deskripsi untuk buku ini.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.5,
                            color: book.description?.isNotEmpty == true
                                ? null
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetadataRow extends StatelessWidget {
  final String label;
  final String value;

  const _MetadataRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
