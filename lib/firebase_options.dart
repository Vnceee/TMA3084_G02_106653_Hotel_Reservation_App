import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('Web is not configured for this project.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are only configured for Android.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD6d9jrWzc_2ZJJXSk_eD71aEvNU2qxr5U',
    appId: '1:78114466898:android:41777e42810630251d838b',
    messagingSenderId: '78114466898',
    projectId: 'tma3084-hotel-106653',
    storageBucket: 'tma3084-hotel-106653.firebasestorage.app',
  );
}
