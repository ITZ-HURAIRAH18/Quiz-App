import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions? get currentPlatform {
    if (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS) {
      return null;
    }
    return web;
  }

  static FirebaseOptions get web => FirebaseOptions(
    apiKey: dotenv.env['FIREBASE_WEB_API_KEY'] ?? '',
    appId: dotenv.env['FIREBASE_WEB_APP_ID'] ?? '',
    messagingSenderId: dotenv.env['FIREBASE_WEB_MESSAGING_SENDER_ID'] ?? '',
    projectId: dotenv.env['FIREBASE_WEB_PROJECT_ID'] ?? '',
    authDomain: dotenv.env['FIREBASE_WEB_AUTH_DOMAIN'] ?? '',
    storageBucket: dotenv.env['FIREBASE_WEB_STORAGE_BUCKET'] ?? '',
    measurementId: dotenv.env['FIREBASE_WEB_MEASUREMENT_ID'],
  );
}
