import 'package:flutter/material.dart';

import '../config/app_routes.dart';
import '../models/api_book_model.dart';
import '../services/book_api_service.dart';
import '../widgets/book_cover_image.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/status_badge.dart';
import 'book_form_screen.dart';

/// Halaman Pencarian Metadata Buku dari REST API publik (Job 11 & Layanan Cloud).
///
/// Menggunakan `FutureBuilder`, package `http`, HTTPS, `timeout`, model `fromJson`,
/// serta menampilkan state loading, error, dan pengembalian data ke halaman pemanggil.
class ApiSearchScreen extends StatefulWidget {
  final bool returnSelection;

  const ApiSearchScreen({super.key, this.returnSelection = true});

  @override
  State<ApiSearchScreen> createState() => _ApiSearchScreenState();
}

class _ApiSearchScreenState extends State<ApiSearchScreen> {
  final BookApiService _apiService = BookApiService();
  final TextEditingController _queryController = TextEditingController();

  Future<List<ApiBookMetadata>>? _searchFuture;
  String _lastQuery = '';

  static const List<String> _quickQueries = [
    'Flutter',
    'Clean Code',
    'Laskar Pelangi',
    'Atomic Habits',
    'Bumi Manusia',
  ];

  @override
  void initState() {
    super.initState();
    // Jalankan pencarian contoh awal agar halaman langsung memperlihatkan data REST API.
    _triggerSearch('Flutter programming');
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  void _triggerSearch(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _lastQuery = trimmed;
      _queryController.text = trimmed;
      _searchFuture = _apiService.searchBooks(trimmed);
    });
  }

  void _selectBook(ApiBookMetadata item) {
    if (widget.returnSelection) {
      Navigator.pop(context, item);
    } else {
      Navigator.pushNamed(
        context,
        AppRoutes.bookForm,
        arguments: BookFormArgs(prefillApiBook: item),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cari Metadata Buku (API)'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _queryController,
                      textInputAction: TextInputAction.search,
                      onSubmitted: _triggerSearch,
                      decoration: InputDecoration(
                        hintText: 'Cari judul, penulis, atau ISBN...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _queryController.text.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _queryController.clear();
                                  setState(() {});
                                },
                                icon: const Icon(Icons.close_rounded),
                              )
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(56, 52),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    onPressed: () => _triggerSearch(_queryController.text),
                    child: const Icon(Icons.search_rounded),
                  ),
                ],
              ),
            ),

            // Kata kunci cepat
            SizedBox(
              height: 40,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: _quickQueries.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final keyword = _quickQueries[index];
                  return ActionChip(
                    label: Text(keyword),
                    onPressed: () => _triggerSearch(keyword),
                  );
                },
              ),
            ),

            const SizedBox(height: 8),

            // Hasil pencarian dengan FutureBuilder (Job 11 & Layanan Cloud)
            Expanded(
              child: FutureBuilder<List<ApiBookMetadata>>(
                future: _searchFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 12),
                          Text('Mengambil metadata buku dari REST API...'),
                        ],
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return EmptyStateView(
                      icon: Icons.cloud_off_rounded,
                      title: 'Gagal Memuat Data API',
                      subtitle: snapshot.error
                          .toString()
                          .replaceFirst('Exception: ', ''),
                      actionLabel: 'Coba Lagi',
                      onAction: () => _triggerSearch(_lastQuery),
                    );
                  }

                  final results = snapshot.data ?? [];
                  if (results.isEmpty) {
                    return EmptyStateView(
                      icon: Icons.search_off_rounded,
                      title: 'Metadata Tidak Ditemukan',
                      subtitle:
                          'Tidak ada hasil untuk "$_lastQuery". Coba kata kunci judul atau ISBN lain.',
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final item = results[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => _selectBook(item),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                BookCoverImage(
                                  coverUrl: item.coverUrl,
                                  width: 64,
                                  height: 92,
                                  borderRadius: 8,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        item.author,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style:
                                            theme.textTheme.bodySmall?.copyWith(
                                          color: theme
                                              .colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 6,
                                        children: [
                                          if (item.publishedYear != null)
                                            StatusBadge(
                                              label: '${item.publishedYear}',
                                              backgroundColor: theme.colorScheme
                                                  .surfaceContainerHighest,
                                              textColor:
                                                  theme.colorScheme.onSurface,
                                            ),
                                          StatusBadge(
                                            label: item.source,
                                            backgroundColor: theme
                                                .colorScheme.primaryContainer
                                                .withValues(alpha: 0.7),
                                            textColor: theme
                                                .colorScheme.onPrimaryContainer,
                                          ),
                                        ],
                                      ),
                                      if (item.isbn != null) ...[
                                        const SizedBox(height: 6),
                                        Text(
                                          'ISBN: ${item.isbn}',
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                            color: theme
                                                .colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.add_circle_outline_rounded,
                                  color: theme.colorScheme.primary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
