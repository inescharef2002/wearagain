import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    throw UnsupportedError('DefaultFirebaseOptions n\'est pas encore configuré pour Android/iOS.');
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: "AIzaSyAsunq8O_9TfrUIyqNoRT0LMFIfaQoyOe8",
    authDomain: "wearagain-8a988.firebaseapp.com",
    projectId: "wearagain-8a988",
    storageBucket: "wearagain-8a988.firebasestorage.app",
    messagingSenderId: "984823049894",
    appId: "1:984823049894:web:046e23eccf872b527b8e67",
    measurementId: "G-PJTXNE8ZM3",
  );
}
