import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:firebase_core/firebase_core.dart';

/// Firebase configuration placeholder.
///
/// Replace this file by running:
/// ```bash
/// dart pub global activate flutterfire_cli
/// flutterfire configure
/// ```
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // TODO: Run `flutterfire configure` to replace these placeholder values.

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDIzxjUO3pIaJ7fvmIjRhNfK4QsXraFpBI',
    appId: '1:182699303136:web:e0c9ad622ff032deb6f085',
    messagingSenderId: '182699303136',
    projectId: 'tripmuse-capstone-anay-2026',
    authDomain: 'tripmuse-capstone-anay-2026.firebaseapp.com',
    storageBucket: 'tripmuse-capstone-anay-2026.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyA0iUZ6_fSO-LvkvQaBsVh0NrN1_URfS0g',
    appId: '1:182699303136:android:9e4ffb8a45d1292db6f085',
    messagingSenderId: '182699303136',
    projectId: 'tripmuse-capstone-anay-2026',
    storageBucket: 'tripmuse-capstone-anay-2026.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'YOUR_IOS_API_KEY',
    appId: 'YOUR_IOS_APP_ID',
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    storageBucket: 'YOUR_PROJECT_ID.appspot.com',
    iosBundleId: 'com.tripmuse.app',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'YOUR_MACOS_API_KEY',
    appId: 'YOUR_MACOS_APP_ID',
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    storageBucket: 'YOUR_PROJECT_ID.appspot.com',
    iosBundleId: 'com.tripmuse.app',
  );
}
