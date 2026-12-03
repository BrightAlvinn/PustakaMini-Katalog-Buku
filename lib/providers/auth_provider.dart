import 'package:flutter/foundation.dart';

import '../models/user_profile_model.dart';
import '../services/auth_service.dart';
import '../services/firebase_bootstrap.dart';
import '../services/preferences_service.dart';

/// Provider autentikasi lintas halaman (Job 9 & Job 12).
class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final PreferencesService _prefsService;

  UserProfile? _userProfile;
  bool _isInitializing = true;
  bool _isLoading = false;
  String? _errorMessage;

  AuthProvider({
    AuthService? authService,
    PreferencesService? prefsService,
  })  : _authService = authService ?? AuthService(),
        _prefsService = prefsService ?? PreferencesService();

  UserProfile? get userProfile => _userProfile;
  bool get isAuthenticated => _userProfile != null;
  bool get isInitializing => _isInitializing;
  bool get isLoading => _isLoading;
  bool get isFirebaseReady => FirebaseBootstrap.isReady;
  String? get firebaseStatusMessage => FirebaseBootstrap.statusMessage;
  String? get errorMessage => _errorMessage;

  /// Memeriksa apakah pengguna sudah login (Firebase Auth atau sesi demo lokal).
  Future<void> checkSession() async {
    _isInitializing = true;
    notifyListeners();

    try {
      final fbUser = _authService.currentFirebaseUser;
      if (fbUser != null) {
        _userProfile = await _authService.fetchOrCreateProfile(fbUser);
      } else {
        final demoActive = await _prefsService.getDemoSessionActive();
        if (demoActive) {
          final libName = await _prefsService.getLibraryName();
          _userProfile = UserProfile(
            uid: 'local_demo',
            displayName: 'Pustakawan Demo',
            email: 'demo@pustakamini.local',
            libraryName: libName,
            isDemoUser: true,
            createdAt: DateTime.now(),
          );
        }
      }
    } catch (e) {
      debugPrint('AuthProvider checkSession error: $e');
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  /// Registrasi pengguna baru lewat Firebase Authentication + Cloud Firestore.
  Future<bool> register({
    required String displayName,
    required String email,
    required String password,
    String libraryName = 'Perpustakaan Pribadi',
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _userProfile = await _authService.register(
        displayName: displayName,
        email: email,
        password: password,
        libraryName: libraryName,
      );
      await _prefsService.setDemoSessionActive(false);
      await _prefsService.setLibraryName(_userProfile!.libraryName);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Login pengguna memakai Firebase Authentication.
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _userProfile = await _authService.login(
        email: email,
        password: password,
      );
      await _prefsService.setDemoSessionActive(false);
      await _prefsService.setLibraryName(_userProfile!.libraryName);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Masuk dengan akun Demo Lokal (SQLite) saat Firebase belum dihubungkan.
  Future<void> loginAsDemo() async {
    _errorMessage = null;
    final libName = await _prefsService.getLibraryName();
    _userProfile = UserProfile(
      uid: 'local_demo',
      displayName: 'Pustakawan Demo',
      email: 'demo@pustakamini.local',
      libraryName: libName,
      isDemoUser: true,
      createdAt: DateTime.now(),
    );
    await _prefsService.setDemoSessionActive(true);
    notifyListeners();
  }

  /// Memperbarui nama tampilan dan nama perpustakaan pengguna.
  Future<bool> updateProfile({
    required String displayName,
    required String libraryName,
  }) async {
    final current = _userProfile;
    if (current == null) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = current.copyWith(
        displayName: displayName.trim(),
        libraryName: libraryName.trim().isEmpty
            ? 'Perpustakaan Pribadi'
            : libraryName.trim(),
      );
      await _authService.updateProfile(updated);
      await _prefsService.setLibraryName(updated.libraryName);
      _userProfile = updated;
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Logout dari Firebase Auth & bersihkan sesi lokal.
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.logout();
      await _prefsService.setDemoSessionActive(false);
      _userProfile = null;
      _errorMessage = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }
}
