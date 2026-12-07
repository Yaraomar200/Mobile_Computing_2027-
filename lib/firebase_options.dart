import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    throw UnsupportedError(
      'Only web is set up for now. Run the app in Chrome.',
    );
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDdCzj4wDhrf0NUAtMhtfQRB_S3Y-yS4J8',
    appId: '1:344724548430:web:618ab290dd4516c7e4cc1f',
    messagingSenderId: '344724548430',
    projectId: 'mobileyara343',
    authDomain: 'mobileyara343.firebaseapp.com',
    storageBucket: 'mobileyara343.firebasestorage.app',
    measurementId: 'G-XD8X3TVXDB',
  );
}
