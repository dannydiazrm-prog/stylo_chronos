import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError('Plataforma no soportada');
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCszDo8x91_ExJFCVZu-Gi9VPyoZmWR0JQ',
    appId: '1:146717685551:web:7b3672b5c7d273cb06d3da',
    messagingSenderId: '146717685551',
    projectId: 'stylo-chronos',
    authDomain: 'stylo-chronos.firebaseapp.com',
    storageBucket: 'stylo-chronos.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCszDo8x91_ExJFCVZu-Gi9VPyoZmWR0JQ', 
    appId: '1:146717685551:android:0000000000000000', 
    messagingSenderId: '146717685551',
    projectId: 'stylo-chronos',
    storageBucket: 'stylo-chronos.firebasestorage.app',
  );
}