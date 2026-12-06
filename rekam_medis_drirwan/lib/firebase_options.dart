import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.windows:
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'Konfigurasi Firebase Windows/macOS belum tersedia. '
          'Jalankan flutterfire configure untuk mendaftarkan platform desktop.',
        );
      default:
        throw UnsupportedError(
          'Konfigurasi Firebase untuk $defaultTargetPlatform belum tersedia. '
          'Jalankan flutterfire configure untuk platform ini.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: "AIzaSyCYN8L0S4nIYwybUpG6uXffmMOEg_dxX6U",
    authDomain: "kp-dr-irwan.firebaseapp.com",
    projectId: "kp-dr-irwan",
    storageBucket: "kp-dr-irwan.firebasestorage.app",
    messagingSenderId: "461843914406",
    appId: "1:461843914406:web:16e00e99e4994949af1e67",
    measurementId: "G-WHGP2GNM1R",
  );
}
