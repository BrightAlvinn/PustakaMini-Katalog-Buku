import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../firebase_options.dart';

/// Mengelola inisialisasi Firebase agar aplikasi tidak crash bila konfigurasi
/// proyek Firebase (`flutterfire configure` / `google-services.json`) belum dipasang.
class FirebaseBootstrap {
  FirebaseBootstrap._();

  static bool _isReady = false;
  static String? _statusMessage;

  static bool get isReady => _isReady;
  static String? get statusMessage => _statusMessage;

  static Future<void> initialize() async {
    try {
      if (Firebase.apps.isNotEmpty) {
        _isReady = true;
        _statusMessage = 'Firebase siap digunakan.';
        return;
      }

      if (DefaultFirebaseOptions.isConfigured) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
        _isReady = true;
        _statusMessage = 'Terhubung ke Firebase via firebase_options.dart.';
      } else {
        // Coba inisialisasi default (berhasil jika google-services.json sudah dipasang).
        await Firebase.initializeApp();
        _isReady = true;
        _statusMessage = 'Terhubung ke Firebase via konfigurasi native.';
      }
    } catch (e) {
      _isReady = false;
      _statusMessage =
          'Firebase belum dikonfigurasi. Jalankan `flutterfire configure` atau pasang `google-services.json` untuk mengaktifkan login & Firestore cloud.';
      debugPrint('FirebaseBootstrap warning: $e');
    }
  }
}
