import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    if (defaultTargetPlatform == TargetPlatform.android) return android;
    throw UnsupportedError('Success Pro supports Android and web only.');
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyC6991j8DAN8fSDF4etajMv5QlQ0nXtOxc',
    appId: '1:1058559739031:web:ca3772e8974373ba3b95d2',
    messagingSenderId: '1058559739031',
    projectId: 'success-pro-3deed',
    authDomain: 'success-pro-3deed.firebaseapp.com',
    storageBucket: 'success-pro-3deed.firebasestorage.app',
    measurementId: 'G-DK0XZHKPH3',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyC6991j8DAN8fSDF4etajMv5QlQ0nXtOxc',
    appId: '1:1058559739031:android:fd4125b0af0d8e5e3b95d2',
    messagingSenderId: '1058559739031',
    projectId: 'success-pro-3deed',
    storageBucket: 'success-pro-3deed.firebasestorage.app',
  );
}
