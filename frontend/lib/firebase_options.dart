import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        throw UnsupportedError(
          'Firebase options are only configured for web in this project.',
        );
      default:
        throw UnsupportedError('Unsupported platform for Firebase options.');
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBDDoqGCclz-uSKui6THcfHnM6ExUkHolE',
    appId: '1:556487782789:web:465231351f13c3b52ad4ec',
    messagingSenderId: '556487782789',
    projectId: 'globaltranslate-d1316',
    authDomain: 'globaltranslate-d1316.firebaseapp.com',
    storageBucket: 'globaltranslate-d1316.firebasestorage.app',
    measurementId: 'G-3ZCMGSCJEB',
  );
}
