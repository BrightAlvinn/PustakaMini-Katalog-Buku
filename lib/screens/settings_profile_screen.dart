import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/app_routes.dart';
import '../providers/auth_provider.dart';
import '../providers/book_provider.dart';
import '../providers/settings_provider.dart';
import '../utils/book_helpers.dart';
import '../utils/validators.dart';

/// Halaman Profil Pengguna (Firestore) & Pengaturan Lokal (SharedPreferences) (Job 8, 9, 10, 12).
class SettingsProfileScreen extends StatefulWidget {
  const SettingsProfileScreen({super.key});

  @override
  State<SettingsProfileScreen> createState() => _SettingsProfileScreenState();
}

class _SettingsProfileScreenState extends State<SettingsProfileScreen> {
  final _profileFormKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _libraryController;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().userProfile;
    final settings = context.read<SettingsProvider>();
    _nameController = TextEditingController(text: user?.displayName ?? '');
    _libraryController = TextEditingController(
      text: user?.libraryName ?? settings.libraryName,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _libraryController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    FocusScope.of(context).unfocus();
    if (!_profileFormKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final settings = context.read<SettingsProvider>();
    final ok = await auth.updateProfile(
      displayName: _nameController.text,
      libraryName: _libraryController.text,
    );
    await settings.setLibraryName(_libraryController.text);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Profil dan nama perpustakaan berhasil diperbarui.'
              : (auth.errorMessage ?? 'Gagal memperbarui profil.'),
        ),
      ),
    );
  }

  Future<void> _logout() async {
    final navigator = Navigator.of(context);
    context.read<BookProvider>().clearSessionData();
    await context.read<AuthProvider>().logout();
    navigator.pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final settings = context.watch<SettingsProvider>();
    final bookProvider = context.watch<BookProvider>();
    final user = auth.userProfile;
    final categoryCounts = bookProvider.categoryCounts;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Profil & Pengaturan')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Bagian 1: Profil Pengguna (Firestore)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _profileFormKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 26,
                            backgroundColor: theme.colorScheme.primaryContainer,
                            child: Icon(
                              Icons.person_rounded,
                              size: 28,
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user?.displayName ?? 'Pengguna',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  user?.email ?? '-',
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
                        controller: _nameController,
                        validator: (v) =>
                            AppValidators.requiredField(v, 'Nama tampilan'),
                        decoration: const InputDecoration(
                          labelText: 'Nama Tampilan',
                          prefixIcon: Icon(Icons.badge_outlined),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _libraryController,
                        validator: (v) => AppValidators.requiredField(
                            v, 'Nama perpustakaan'),
                        decoration: const InputDecoration(
                          labelText: 'Nama Perpustakaan',
                          prefixIcon: Icon(Icons.local_library_outlined),
                        ),
                      ),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        onPressed: auth.isLoading ? null : _saveProfile,
                        icon: const Icon(Icons.save_outlined),
                        label: const Text('Simpan Profil'),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Bagian 2: Pengaturan Lokal (SharedPreferences - Job 10)
            Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                    child: Text(
                      'Pengaturan Tampilan (SharedPreferences)',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SwitchListTile(
                    title: const Text('Mode Gelap (Dark Mode)'),
                    subtitle: const Text('Tema tersimpan otomatis di perangkat'),
                    secondary: const Icon(Icons.dark_mode_outlined),
                    value: settings.isDarkMode,
                    onChanged: settings.setDarkMode,
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: const Text('Tampilan Grid Katalog'),
                    subtitle: const Text('Aktifkan untuk melihat sampul 2-4 kolom'),
                    secondary: const Icon(Icons.grid_view_rounded),
                    value: settings.isGridView,
                    onChanged: settings.setGridView,
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: DropdownButtonFormField<BookSortOrder>(
                      initialValue: settings.sortOrder,
                      decoration: const InputDecoration(
                        labelText: 'Urutan Default Katalog',
                        prefixIcon: Icon(Icons.sort_rounded),
                      ),
                      items: BookSortOrder.values
                          .map(
                            (order) => DropdownMenuItem<BookSortOrder>(
                              value: order,
                              child: Text(order.label),
                            ),
                          )
                          .toList(),
                      onChanged: (order) {
                        if (order != null) {
                          settings.setSortOrder(order);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Bagian 3: Distribusi Kategori (Map<String, int>)
            if (categoryCounts.isNotEmpty) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Distribusi Koleksi per Kategori',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: categoryCounts.entries
                            .map(
                              (entry) => Chip(
                                label: Text('${entry.key}: ${entry.value}'),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Bagian 4: Informasi Arsitektur Cloud
            Card(
              child: ListTile(
                leading: Icon(
                  bookProvider.isCloudSyncActive
                      ? Icons.cloud_done_rounded
                      : Icons.cloud_queue_rounded,
                  color: theme.colorScheme.primary,
                ),
                title: const Text('Status Layanan Cloud (BaaS)'),
                subtitle: Text(
                  bookProvider.isCloudSyncActive
                      ? 'Terhubung ke Firebase Auth & Cloud Firestore dengan cache lokal SQLite.'
                      : 'Berjalan dalam mode penyimpanan lokal SQLite. Hubungkan Firebase untuk sinkronisasi cloud.',
                ),
              ),
            ),

            const SizedBox(height: 20),

            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
                side: BorderSide(color: theme.colorScheme.error),
              ),
              onPressed: _logout,
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Keluar dari Akun'),
            ),
          ],
        ),
      ),
    );
  }
}
