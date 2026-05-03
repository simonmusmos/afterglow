import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) throw UnsupportedError('Web not configured.');
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => android,
      TargetPlatform.iOS => ios,
      TargetPlatform.macOS => ios,
      _ => throw UnsupportedError('Unsupported platform.'),
    };
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAr-yjoH9dj3OShsCJAN9yLUQmX8nQ6ltk',
    appId: '1:940208714179:android:e98ba213a6dbe2fa338d76',
    messagingSenderId: '940208714179',
    projectId: 'afterglow-3a230',
    storageBucket: 'afterglow-3a230.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCBCLvJvgxtd1-4H4ZyWsXOIWw5nX30kyI',
    appId: '1:940208714179:ios:a73e86c4d5671796338d76',
    messagingSenderId: '940208714179',
    projectId: 'afterglow-3a230',
    storageBucket: 'afterglow-3a230.firebasestorage.app',
    iosBundleId: 'com.malaiahlabs.afterglow',
  );
}
