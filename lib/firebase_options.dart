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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for ios - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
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
    apiKey: 'AIzaSyAWRiCbPp_dKtMYtULsk8XKlcfM5jbT1yA',
    appId: '1:191599187010:web:bf00ce1ed68bbe228309db',
    messagingSenderId: '191599187010',
    projectId: 'my-money-026',
    authDomain: 'my-money-026.firebaseapp.com',
    storageBucket: 'my-money-026.firebasestorage.app',
    measurementId: 'G-WVJGDD4JY8',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAjzhNyHVuMWt3HkEyA4Y3_hc2JLRg9Dfg',
    appId: '1:191599187010:android:77d516ef5bb511fc8309db',
    messagingSenderId: '191599187010',
    projectId: 'my-money-026',
    storageBucket: 'my-money-026.firebasestorage.app',
  );
}
