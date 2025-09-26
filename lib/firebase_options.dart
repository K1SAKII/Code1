import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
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
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCsvJrhGvkq68yIanGS5B-5SrO5d_mO3Oo',
    appId: '1:1041508907091:android:39f8e0e41fd76e38f4eea6',
    messagingSenderId: '1041508907091',
    projectId: 'seaguard-c18c2',
    storageBucket: 'seaguard-c18c2.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCsvJrhGvkq68yIanGS5B-5SrO5d_mO3Oo',
    appId: '1:1041508907091:android:39f8e0e41fd76e38f4eea6',
    messagingSenderId: '1041508907091',
    projectId: 'seaguard-c18c2',
    storageBucket: 'seaguard-c18c2.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCsvJrhGvkq68yIanGS5B-5SrO5d_mO3Oo',
    appId: '1:1041508907091:android:39f8e0e41fd76e38f4eea6',
    messagingSenderId: '546705551199',
    projectId: 'seaguard-c18c2',
    storageBucket: 'seaguard-c18c2.firebasestorage.app',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyCsvJrhGvkq68yIanGS5B-5SrO5d_mO3Oo',
    appId: '1:1041508907091:android:39f8e0e41fd76e38f4eea6',
    messagingSenderId: '546705551199',
    projectId: 'seaguard-c18c2',
    storageBucket: 'seaguard-c18c2.firebasestorage.app',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyCsvJrhGvkq68yIanGS5B-5SrO5d_mO3Oo',
    appId: '1:1041508907091:android:39f8e0e41fd76e38f4eea6',
    messagingSenderId: '546705551199',
    projectId: 'seaguard-c18c2',
    storageBucket: 'seaguard-c18c2.firebasestorage.app',
  );
}
