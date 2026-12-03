import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_profile_model.dart';
import 'firebase_bootstrap.dart';

/// Layanan autentikasi menggunakan Firebase Authentication dan penyimpanan profil
/// pengguna di Cloud Firestore (`users/{uid}`) (Job 12).
class AuthService {
  FirebaseAuth? get _auth =>
      FirebaseBootstrap.isReady ? FirebaseAuth.instance : null;

  FirebaseFirestore? get _firestore =>
      FirebaseBootstrap.isReady ? FirebaseFirestore.instance : null;

  User? get currentFirebaseUser => _auth?.currentUser;

  Stream<User?> authStateChanges() {
    final auth = _auth;
    if (auth == null) return const Stream<User?>.empty();
    return auth.authStateChanges();
  }

  /// Registrasi akun baru di Firebase Auth sekaligus membuat dokumen profil di Firestore.
  Future<UserProfile> register({
    required String displayName,
    required String email,
    required String password,
    String libraryName = 'Perpustakaan Pribadi',
  }) async {
    final auth = _auth;
    final firestore = _firestore;
    if (auth == null || firestore == null) {
      throw Exception(
        'Firebase belum dikonfigurasi. Hubungkan proyek Firebase terlebih dahulu.',
      );
    }

    try {
      final credential = await auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw Exception('Gagal membuat akun pengguna.');
      }

      await user.updateDisplayName(displayName.trim());

      final profile = UserProfile(
        uid: user.uid,
        displayName: displayName.trim(),
        email: email.trim(),
        libraryName: libraryName.trim().isEmpty
            ? 'Perpustakaan Pribadi'
            : libraryName.trim(),
        createdAt: DateTime.now(),
      );

      await firestore.collection('users').doc(user.uid).set(profile.toMap());
      return profile;
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapFirebaseAuthError(e));
    }
  }

  /// Login pengguna memakai Firebase Authentication.
  Future<UserProfile> login({
    required String email,
    required String password,
  }) async {
    final auth = _auth;
    if (auth == null) {
      throw Exception(
        'Firebase belum dikonfigurasi. Gunakan Mode Demo Lokal atau pasang konfigurasi Firebase.',
      );
    }

    try {
      final credential = await auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw Exception('Gagal masuk ke akun.');
      }
      return await fetchOrCreateProfile(user);
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapFirebaseAuthError(e));
    }
  }

  /// Mengambil dokumen profil pengguna di Cloud Firestore (`users/{uid}`).
  Future<UserProfile> fetchOrCreateProfile(User user) async {
    final firestore = _firestore;
    if (firestore == null) {
      return UserProfile(
        uid: user.uid,
        displayName: user.displayName ?? 'Pengguna PustakaMini',
        email: user.email ?? '',
        createdAt: DateTime.now(),
      );
    }

    try {
      final doc = await firestore.collection('users').doc(user.uid).get();
      if (doc.exists && doc.data() != null) {
        return UserProfile.fromMap(doc.data()!);
      }

      final fallbackProfile = UserProfile(
        uid: user.uid,
        displayName: user.displayName?.isNotEmpty == true
            ? user.displayName!
            : (user.email?.split('@').first ?? 'Pengguna PustakaMini'),
        email: user.email ?? '',
        createdAt: DateTime.now(),
      );
      await firestore
          .collection('users')
          .doc(user.uid)
          .set(fallbackProfile.toMap());
      return fallbackProfile;
    } catch (_) {
      return UserProfile(
        uid: user.uid,
        displayName: user.displayName ?? 'Pengguna PustakaMini',
        email: user.email ?? '',
        createdAt: DateTime.now(),
      );
    }
  }

  /// Memperbarui profil pengguna di Cloud Firestore.
  Future<void> updateProfile(UserProfile profile) async {
    final firestore = _firestore;
    if (firestore == null || profile.isDemoUser) return;

    await firestore
        .collection('users')
        .doc(profile.uid)
        .set(profile.toMap(), SetOptions(merge: true));

    final current = _auth?.currentUser;
    if (current != null && current.displayName != profile.displayName) {
      await current.updateDisplayName(profile.displayName);
    }
  }

  /// Logout dari Firebase Authentication.
  Future<void> logout() async {
    await _auth?.signOut();
  }

  String _mapFirebaseAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-not-found':
      case 'invalid-credential':
        return 'Email atau kata sandi salah.';
      case 'wrong-password':
        return 'Kata sandi yang dimasukkan salah.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan masuk.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah (minimal 6 karakter).';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet. Periksa jaringan Anda.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi beberapa saat.';
      default:
        return e.message ?? 'Terjadi kesalahan autentikasi (${e.code}).';
    }
  }
}
