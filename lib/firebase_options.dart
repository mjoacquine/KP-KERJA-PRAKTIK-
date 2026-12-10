import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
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

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDxnt2kFVZ040KUWiEg82Fy9IgyssP5zTU',
    appId: '1:461843914406:ios:1bf8358daaaef544af1e67',
    messagingSenderId: '461843914406',
    projectId: 'kp-dr-irwan',
    storageBucket: 'kp-dr-irwan.firebasestorage.app',
    iosBundleId: 'com.example.rekamMedisDrirwan',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyCYN8L0S4nIYwybUpG6uXffmMOEg_dxX6U',
    appId: '1:461843914406:web:253f8dc4f48fe1cfaf1e67',
    messagingSenderId: '461843914406',
    projectId: 'kp-dr-irwan',
    authDomain: 'kp-dr-irwan.firebaseapp.com',
    storageBucket: 'kp-dr-irwan.firebasestorage.app',
    measurementId: 'G-5M0DJM0EYD',
  );
}
