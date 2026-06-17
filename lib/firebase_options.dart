// Сгенерируйте этот файл командой:
//   dart pub global activate flutterfire_cli
//   flutterfire configure
//
// До настройки проекта в Firebase Console приложение не подключится к backend.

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
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions не настроены для $defaultTargetPlatform. '
          'Выполните flutterfire configure.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBBewqHCsi9SC_uxvb4MSbqyz_k30VrXUc',
    appId: '1:921315700745:web:db220d3158d48557b988d8',
    messagingSenderId: '921315700745',
    projectId: 'studyflow-f8374',
    authDomain: 'studyflow-f8374.firebaseapp.com',
    storageBucket: 'studyflow-f8374.firebasestorage.app',
    measurementId: 'G-6M5WP4B86Q',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBJZFfciNkPaMjhNrRQlwmyBIbVkOKVMDg',
    appId: '1:921315700745:android:048610e0d2ff1981b988d8',
    messagingSenderId: '921315700745',
    projectId: 'studyflow-f8374',
    storageBucket: 'studyflow-f8374.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBwxL9yychXRGX4X1tsyiV1QCoByISzEGA',
    appId: '1:921315700745:ios:369f85fdf0285f2ab988d8',
    messagingSenderId: '921315700745',
    projectId: 'studyflow-f8374',
    storageBucket: 'studyflow-f8374.firebasestorage.app',
    iosBundleId: 'com.studyflow.studyflow',
  );
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBwxL9yychXRGX4X1tsyiV1QCoByISzEGA',
    appId: '1:921315700745:ios:369f85fdf0285f2ab988d8',
    messagingSenderId: '921315700745',
    projectId: 'studyflow-f8374',
    storageBucket: 'studyflow-f8374.firebasestorage.app',
    iosBundleId: 'com.studyflow.studyflow',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBBewqHCsi9SC_uxvb4MSbqyz_k30VrXUc',
    appId: '1:921315700745:web:487f222fa6149c69b988d8',
    messagingSenderId: '921315700745',
    projectId: 'studyflow-f8374',
    authDomain: 'studyflow-f8374.firebaseapp.com',
    storageBucket: 'studyflow-f8374.firebasestorage.app',
    measurementId: 'G-FGFQZFL3FV',
  );
}
