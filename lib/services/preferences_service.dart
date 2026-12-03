import 'package:shared_preferences/shared_preferences.dart';

import '../utils/book_helpers.dart';

/// Layanan penyimpanan pengaturan lokal memakai SharedPreferences (Job 10).
class PreferencesService {
  static const String _keyDarkMode = 'pref_dark_mode';
  static const String _keyGridView = 'pref_grid_view';
  static const String _keySortOrder = 'pref_sort_order';
  static const String _keyLibraryName = 'pref_library_name';
  static const String _keyDemoSession = 'pref_demo_session';

  Future<bool> getDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyDarkMode) ?? false;
  }

  Future<void> setDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyDarkMode, value);
  }

  Future<bool> getIsGridView() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyGridView) ?? false;
  }

  Future<void> setIsGridView(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyGridView, value);
  }

  Future<BookSortOrder> getSortOrder() async {
    final prefs = await SharedPreferences.getInstance();
    final key = prefs.getString(_keySortOrder);
    return BookSortOrder.fromKey(key);
  }

  Future<void> setSortOrder(BookSortOrder order) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keySortOrder, order.key);
  }

  Future<String> getLibraryName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLibraryName) ?? 'Perpustakaan Pribadi';
  }

  Future<void> setLibraryName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLibraryName, name.trim());
  }

  Future<bool> getDemoSessionActive() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyDemoSession) ?? false;
  }

  Future<void> setDemoSessionActive(bool active) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyDemoSession, active);
  }
}
