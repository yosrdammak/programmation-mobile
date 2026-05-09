// lib/firebase_options.dart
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
      default:
        throw UnsupportedError(
          'Plateforme non supportée: ${defaultTargetPlatform}',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDFqMUVflrPG48uWsrKy86s2OoASX7bDeI',
    appId: '1:929767755300:web:xxxxxxxxxxxxxxxx',
    messagingSenderId: '929767755300',
    projectId: 'food-calorie-scanner-a1b9a',
    authDomain: 'food-calorie-scanner-a1b9a.firebaseapp.com',
    // ✅ URL CORRECTE pour Realtime Database (region europe-west1)
    databaseURL: 'https://food-calorie-scanner-a1b9a-default-rtdb.europe-west1.firebasedatabase.app',
    storageBucket: 'food-calorie-scanner-a1b9a.firebasestorage.app',
    measurementId: 'G-XXXXXXXXXX',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDFqMUVflrPG48uWsrKy86s2OoASX7bDeI',
    appId: '1:929767755300:android:f22267d5f538b131ac52b1',
    messagingSenderId: '929767755300',
    projectId: 'food-calorie-scanner-a1b9a',
    // ✅ URL CORRECTE pour Android
    databaseURL: 'https://food-calorie-scanner-a1b9a-default-rtdb.europe-west1.firebasedatabase.app',
    storageBucket: 'food-calorie-scanner-a1b9a.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDFqMUVflrPG48uWsrKy86s2OoASX7bDeI',
    appId: '1:929767755300:ios:xxxxxxxxxxxxxxxx',
    messagingSenderId: '929767755300',
    projectId: 'food-calorie-scanner-a1b9a',
    databaseURL: 'https://food-calorie-scanner-a1b9a-default-rtdb.europe-west1.firebasedatabase.app',
    storageBucket: 'food-calorie-scanner-a1b9a.firebasestorage.app',
    iosClientId: 'com.googleusercontent.apps.929767755300-xxxxxxxxxxxx',
    iosBundleId: 'com.example.foodscanner',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDFqMUVflrPG48uWsrKy86s2OoASX7bDeI',
    appId: '1:929767755300:ios:xxxxxxxxxxxxxxxx',
    messagingSenderId: '929767755300',
    projectId: 'food-calorie-scanner-a1b9a',
    databaseURL: 'https://food-calorie-scanner-a1b9a-default-rtdb.europe-west1.firebasedatabase.app',
    storageBucket: 'food-calorie-scanner-a1b9a.firebasestorage.app',
  );
}