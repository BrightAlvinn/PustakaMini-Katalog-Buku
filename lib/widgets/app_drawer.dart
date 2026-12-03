import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/app_routes.dart';
import '../providers/auth_provider.dart';
import '../providers/book_provider.dart';
import '../utils/book_helpers.dart';

/// Drawer navigasi lintas halaman dan pintasan filter katalog (Job 8).
class AppDrawer extends StatelessWidget {
  final VoidCallback onAddBook;
  final VoidCallback onOpenApiSearch;

  const AppDrawer({
    super.key,
    required this.onAddBook,
    required this.onOpenApiSearch,
  });

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final bookProvider = context.watch<BookProvider>();
    final user = auth.userProfile;
    final stats = bookProvider.stats;
    final theme = Theme.of(context);

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    theme.colorScheme.primary,
                    theme.colorScheme.primary.withValues(alpha: 0.78),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ClipOval(
                        child: Image.asset(
                          'assets/images/logo_pustaka.png',
                          width: 48,
                          height: 48,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user?.displayName ?? 'Pengguna PustakaMini',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              user?.email ?? '-',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      user?.isDemoUser == true
                          ? 'Mode Demo Lokal (SQLite)'
                          : 'Cloud Sync Aktif (Firestore)',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _DrawerFilterTile(
                    icon: Icons.library_books_rounded,
                    title: 'Semua Koleksi',
                    count: stats['total'] ?? 0,
                    selected: bookProvider.activeFilter == BookFilter.semua,
                    onTap: () {
                      bookProvider.setFilter(BookFilter.semua);
                      Navigator.pop(context);
                    },
                  ),
                  _DrawerFilterTile(
                    icon: Icons.assignment_return_outlined,
                    title: 'Sedang Dipinjam',
                    count: stats['borrowed'] ?? 0,
                    selected: bookProvider.activeFilter == BookFilter.dipinjam,
                    onTap: () {
                      bookProvider.setFilter(BookFilter.dipinjam);
                      Navigator.pop(context);
                    },
                  ),
                  _DrawerFilterTile(
                    icon: Icons.favorite_rounded,
                    title: 'Buku Favorit',
                    count: stats['favorite'] ?? 0,
                    selected: bookProvider.activeFilter == BookFilter.favorit,
                    onTap: () {
                      bookProvider.setFilter(BookFilter.favorit);
                      Navigator.pop(context);
                    },
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.add_circle_outline_rounded),
                    title: const Text('Tambah Buku Manual'),
                    onTap: () {
                      Navigator.pop(context);
                      onAddBook();
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.travel_explore_rounded),
                    title: const Text('Cari Metadata Online (API)'),
                    subtitle: const Text('Google Books / Open Library'),
                    onTap: () {
                      Navigator.pop(context);
                      onOpenApiSearch();
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.settings_outlined),
                    title: const Text('Profil & Pengaturan'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, AppRoutes.settings);
                    },
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: Icon(Icons.logout_rounded, color: theme.colorScheme.error),
              title: Text(
                'Keluar',
                style: TextStyle(
                  color: theme.colorScheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onTap: () async {
                final navigator = Navigator.of(context);
                navigator.pop();
                context.read<BookProvider>().clearSessionData();
                await context.read<AuthProvider>().logout();
                navigator.pushNamedAndRemoveUntil(
                  AppRoutes.login,
                  (_) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerFilterTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const _DrawerFilterTile({
    required this.icon,
    required this.title,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(
        icon,
        color: selected ? theme.colorScheme.primary : null,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          color: selected ? theme.colorScheme.primary : null,
        ),
      ),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: selected
              ? theme.colorScheme.primaryContainer
              : theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          '$count',
          style: theme.textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      selected: selected,
      onTap: onTap,
    );
  }
}
