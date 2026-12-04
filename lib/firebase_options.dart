import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Konfigurasi Firebase untuk PustakaMini.
class DefaultFirebaseOptions {
  static const String _placeholder = 'YOUR_FIREBASE_API_KEY';

  /// Bernilai `true` apabila kredensial Firebase sudah diisi.
  static bool get isConfigured =>
      android.apiKey != _placeholder && android.appId != 'YOUR_ANDROID_APP_ID';

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        return android;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: "AIzaSyCG51UTVmhjVpLQ-c6M-PiUIc0kL81aRMI",
    authDomain: "pustakamini-katalog.firebaseapp.com",
    projectId: "pustakamini-katalog",
    storageBucket: "pustakamini-katalog.firebasestorage.app",
    messagingSenderId: "542691305263",
    appId: "1:542691305263:web:d75219a474a9c68e7f23da",
    measurementId: "G-ET5MG684Z4"
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBUFO38oGDZIVT00G5eXTjBpe_LqMbMO5o',
    appId: '1:542691305263:android:e0368551dfad2caa7f23da',
    messagingSenderId: '542691305263',
    projectId: 'pustakamini-katalog',
    storageBucket: 'pustakamini-katalog.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDB5lkKtsxq7D0VxgQGKtVen40lBGqGW_c',
    appId: '1:542691305263:ios:343c7b6c48ac83187f23da',
    messagingSenderId: '542691305263',
    projectId: 'pustakamini-katalog',
    storageBucket: 'pustakamini-katalog.firebasestorage.app',
    iosBundleId: 'com.example.pustakaMini',
  );
}