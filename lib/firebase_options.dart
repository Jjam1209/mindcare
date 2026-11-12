import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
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
        return ios;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        return web; // Use web config for Linux
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }


  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCtGgOijgMCbbr-ezv7nnpGTnsHZyMDFyc',
    appId: '1:13230260494:web:YOUR_WEB_APP_ID',
    messagingSenderId: '13230260494',
    projectId: 'mindcare-3d015',
    authDomain: 'mindcare-3d015.firebaseapp.com',
    storageBucket: 'mindcare-3d015.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCtGgOijgMCbbr-ezv7nnpGTnsHZyMDFyc',
    appId: '1:13230260494:android:9dbe2fe53a92c08fe6d75f',
    messagingSenderId: '13230260494',
    projectId: 'mindcare-3d015',
    storageBucket: 'mindcare-3d015.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCtGgOijgMCbbr-ezv7nnpGTnsHZyMDFyc',
    appId: '1:13230260494:ios:YOUR_IOS_APP_ID',
    messagingSenderId: '13230260494',
    projectId: 'mindcare-3d015',
    storageBucket: 'mindcare-3d015.firebasestorage.app',
    iosBundleId: 'com.example.mciApp',
  );

  // Windows uses the same credentials as the web app
  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyCtGgOijgMCbbr-ezv7nnpGTnsHZyMDFyc',
    appId: '1:13230260494:web:c8e4f5a6b7d8e9f0a1b2c3', // Windows app ID
    messagingSenderId: '13230260494',
    projectId: 'mindcare-3d015',
    authDomain: 'mindcare-3d015.firebaseapp.com',
    storageBucket: 'mindcare-3d015.firebasestorage.app',
  );
}

