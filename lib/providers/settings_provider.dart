import 'package:flutter/material.dart';

import '../services/preferences_service.dart';
import '../utils/book_helpers.dart';

/// Provider pengaturan aplikasi menggunakan ChangeNotifier + SharedPreferences (Job 9 & 10).
class SettingsProvider extends ChangeNotifier {
  final PreferencesService _prefsService;

  bool _isDarkMode = false;
  bool _isGridView = false;
  BookSortOrder _sortOrder = BookSortOrder.terbaru;
  String _libraryName = 'Perpustakaan Pribadi';
  bool _isLoaded = false;

  SettingsProvider({PreferencesService? prefsService})
      : _prefsService = prefsService ?? PreferencesService();

  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;
  bool get isGridView => _isGridView;
  BookSortOrder get sortOrder => _sortOrder;
  String get libraryName => _libraryName;
  bool get isLoaded => _isLoaded;

  Future<void> loadSettings() async {
    _isDarkMode = await _prefsService.getDarkMode();
    _isGridView = await _prefsService.getIsGridView();
    _sortOrder = await _prefsService.getSortOrder();
    _libraryName = await _prefsService.getLibraryName();
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _isDarkMode = value;
    notifyListeners();
    await _prefsService.setDarkMode(value);
  }

  Future<void> toggleViewMode() async {
    await setGridView(!_isGridView);
  }

  Future<void> setGridView(bool value) async {
    _isGridView = value;
    notifyListeners();
    await _prefsService.setIsGridView(value);
  }

  Future<void> setSortOrder(BookSortOrder order) async {
    _sortOrder = order;
    notifyListeners();
    await _prefsService.setSortOrder(order);
  }

  Future<void> setLibraryName(String name) async {
    final cleaned = name.trim().isEmpty ? 'Perpustakaan Pribadi' : name.trim();
    _libraryName = cleaned;
    notifyListeners();
    await _prefsService.setLibraryName(cleaned);
  }
}
