import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/app_routes.dart';
import '../models/api_book_model.dart';
import '../models/book_model.dart';
import '../providers/auth_provider.dart';
import '../providers/book_provider.dart';
import '../providers/settings_provider.dart';
import '../utils/book_helpers.dart';
import '../widgets/app_drawer.dart';
import '../widgets/book_card.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/stat_summary_card.dart';
import 'book_form_screen.dart';

/// Halaman utama katalog buku PustakaMini (Job 4, 5, 6, 8, 9, 10, 12).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadCatalog());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCatalog({bool forceRefresh = false}) async {
    final auth = context.read<AuthProvider>();
    final user = auth.userProfile;
    if (user == null) return;

    await context.read<BookProvider>().loadBooks(
          ownerId: user.uid,
          useCloudSync: !user.isDemoUser && auth.isFirebaseReady,
          forceRefresh: forceRefresh,
        );
  }

  Future<void> _openAddBookForm({ApiBookMetadata? prefill}) async {
    final result = await Navigator.pushNamed(
      context,
      AppRoutes.bookForm,
      arguments: BookFormArgs(prefillApiBook: prefill),
    );

    if (!mounted) return;
    if (result is Book) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Buku "${result.title}" berhasil ditambahkan.')),
      );
    }
  }

  Future<void> _openApiSearch() async {
    final selected = await Navigator.pushNamed(
      context,
      AppRoutes.apiSearch,
      arguments: true,
    );
    if (!mounted) return;
    if (selected is ApiBookMetadata) {
      await _openAddBookForm(prefill: selected);
    }
  }

  Future<void> _openBookDetail(Book book) async {
    final result = await Navigator.pushNamed(
      context,
      AppRoutes.bookDetail,
      arguments: book.id,
    );
    if (!mounted) return;
    if (result is String && result.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final settings = context.watch<SettingsProvider>();
    final bookProvider = context.watch<BookProvider>();
    final theme = Theme.of(context);

    final books = bookProvider.filteredBooks(settings.sortOrder);
    final stats = bookProvider.stats;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final gridColumns = screenWidth >= 900
        ? 4
        : screenWidth >= 600
            ? 3
            : 2;

    final categories = ['Semua', ...BookHelpers.defaultCategories];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('PustakaMini'),
            Text(
              auth.userProfile?.libraryName ?? settings.libraryName,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.appBarTheme.foregroundColor?.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Cari Metadata Online (API)',
            onPressed: _openApiSearch,
            icon: const Icon(Icons.travel_explore_rounded),
          ),
          IconButton(
            tooltip: settings.isGridView ? 'Tampilan Daftar' : 'Tampilan Grid',
            onPressed: settings.toggleViewMode,
            icon: Icon(
              settings.isGridView
                  ? Icons.view_list_rounded
                  : Icons.grid_view_rounded,
            ),
          ),
          PopupMenuButton<BookSortOrder>(
            tooltip: 'Urutkan Buku',
            icon: const Icon(Icons.sort_rounded),
            initialValue: settings.sortOrder,
            onSelected: settings.setSortOrder,
            itemBuilder: (context) => BookSortOrder.values
                .map(
                  (order) => PopupMenuItem<BookSortOrder>(
                    value: order,
                    child: Row(
                      children: [
                        Icon(
                          settings.sortOrder == order
                              ? Icons.radio_button_checked
                              : Icons.radio_button_off,
                          size: 18,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(order.label),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
      drawer: AppDrawer(
        onAddBook: () => _openAddBookForm(),
        onOpenApiSearch: _openApiSearch,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _loadCatalog(forceRefresh: true),
          child: Column(
            children: [
              // Ringkasan Statistik (Row + Expanded + Container + Padding)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Row(
                  children: [
                    StatSummaryCard(
                      title: 'Semua',
                      count: stats['total'] ?? 0,
                      icon: Icons.menu_book_rounded,
                      accentColor: theme.colorScheme.primary,
                      isSelected: bookProvider.activeFilter == BookFilter.semua,
                      onTap: () => bookProvider.setFilter(BookFilter.semua),
                    ),
                    const SizedBox(width: 8),
                    StatSummaryCard(
                      title: 'Dipinjam',
                      count: stats['borrowed'] ?? 0,
                      icon: Icons.schedule_rounded,
                      accentColor: Colors.orange.shade700,
                      isSelected:
                          bookProvider.activeFilter == BookFilter.dipinjam,
                      onTap: () => bookProvider.setFilter(BookFilter.dipinjam),
                    ),
                    const SizedBox(width: 8),
                    StatSummaryCard(
                      title: 'Favorit',
                      count: stats['favorite'] ?? 0,
                      icon: Icons.favorite_rounded,
                      accentColor: Colors.redAccent,
                      isSelected:
                          bookProvider.activeFilter == BookFilter.favorit,
                      onTap: () => bookProvider.setFilter(BookFilter.favorit),
                    ),
                  ],
                ),
              ),

              // Kolom Pencarian Lokal
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: TextField(
                  controller: _searchController,
                  onChanged: bookProvider.setSearchQuery,
                  decoration: InputDecoration(
                    hintText: 'Cari judul, penulis, ISBN, atau peminjam...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: bookProvider.searchQuery.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              bookProvider.setSearchQuery('');
                            },
                            icon: const Icon(Icons.close_rounded),
                          )
                        : null,
                  ),
                ),
              ),

              // Filter Kategori Horizontal
              SizedBox(
                height: 44,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    final isSelected = bookProvider.selectedCategory == category;
                    return FilterChip(
                      label: Text(category),
                      selected: isSelected,
                      onSelected: (_) =>
                          bookProvider.setSelectedCategory(category),
                    );
                  },
                ),
              ),

              // Info status sinkronisasi ringan
              if (bookProvider.isSyncing || bookProvider.statusMessage != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 2),
                  child: Row(
                    children: [
                      if (bookProvider.isSyncing)
                        const SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      else
                        Icon(
                          bookProvider.isCloudSyncActive
                              ? Icons.cloud_done_outlined
                              : Icons.storage_rounded,
                          size: 14,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          bookProvider.isSyncing
                              ? 'Menyinkronkan dengan Cloud Firestore...'
                              : (bookProvider.statusMessage ?? ''),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Daftar / Grid Buku
              Expanded(
                child: bookProvider.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : books.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              EmptyStateView(
                                icon: Icons.auto_stories_outlined,
                                title: bookProvider.allBooks.isEmpty
                                    ? 'Katalog Buku Masih Kosong'
                                    : 'Tidak Ada Buku yang Cocok',
                                subtitle: bookProvider.allBooks.isEmpty
                                    ? 'Tambahkan buku secara manual atau cari metadata sampul & penulis secara otomatis dari REST API.'
                                    : 'Coba ubah kata kunci pencarian, status filter, atau kategori.',
                                actionLabel: bookProvider.allBooks.isEmpty
                                    ? 'Tambah Buku Pertama'
                                    : 'Reset Filter',
                                onAction: () {
                                  if (bookProvider.allBooks.isEmpty) {
                                    _openAddBookForm();
                                  } else {
                                    _searchController.clear();
                                    bookProvider.setSearchQuery('');
                                    bookProvider.setFilter(BookFilter.semua);
                                    bookProvider.setSelectedCategory('Semua');
                                  }
                                },
                              ),
                            ],
                          )
                        : settings.isGridView
                            ? GridView.builder(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 8, 16, 88),
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: gridColumns,
                                  childAspectRatio: 0.64,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                ),
                                itemCount: books.length,
                                itemBuilder: (context, index) {
                                  final book = books[index];
                                  return BookCard(
                                    book: book,
                                    isGrid: true,
                                    onTap: () => _openBookDetail(book),
                                    onToggleFavorite: () =>
                                        bookProvider.toggleFavorite(book),
                                  );
                                },
                              )
                            : ListView.builder(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 8, 16, 88),
                                itemCount: books.length,
                                itemBuilder: (context, index) {
                                  final book = books[index];
                                  return BookCard(
                                    book: book,
                                    isGrid: false,
                                    onTap: () => _openBookDetail(book),
                                    onToggleFavorite: () =>
                                        bookProvider.toggleFavorite(book),
                                  );
                                },
                              ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddBookForm(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah Buku'),
      ),
    );
  }
}
