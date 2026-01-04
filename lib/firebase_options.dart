import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

/// `FirebaseOptions` that holds configuration for Firebase initialization.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return android;
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return ios;
    }
    if (defaultTargetPlatform == TargetPlatform.macOS) {
      return macos;
    }
    if (defaultTargetPlatform == TargetPlatform.windows) {
      return windows;
    }
    if (defaultTargetPlatform == TargetPlatform.linux) {
      return linux;
    }
    if (defaultTargetPlatform == TargetPlatform.fuchsia) {
      return fuchsia;
    }
    throw UnsupportedError(
      'DefaultFirebaseOptions are not supported for this platform.',
    );
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAWGzKJpX4Uj5rmXAOovdp6EVBUU2PiyO8',
    appId: '1:535683350376:android:2ca9c6a33eb2ccfb33e0dd',
    messagingSenderId: '535683350376',
    projectId: 'sejulink',
    storageBucket: 'sejulink.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAWGzKJpX4Uj5rmXAOovdp6EVBUU2PiyO8',
    appId: '1:535683350376:ios:2ca9c6a33eb2ccfb33e0dd',
    messagingSenderId: '535683350376',
    projectId: 'sejulink',
    storageBucket: 'sejulink.firebasestorage.app',
    androidClientId:
        '535683350376-6d0ap1oklea36foqtusolhh6mller164.apps.googleusercontent.com',
    iosClientId:
        '535683350376-4egh7vla1vf43qn2jisf1h0eiheshjl7.apps.googleusercontent.com',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyAWGzKJpX4Uj5rmXAOovdp6EVBUU2PiyO8',
    appId: '1:535683350376:ios:2ca9c6a33eb2ccfb33e0dd',
    messagingSenderId: '535683350376',
    projectId: 'sejulink',
    storageBucket: 'sejulink.firebasestorage.app',
    androidClientId:
        '535683350376-6d0ap1oklea36foqtusolhh6mller164.apps.googleusercontent.com',
    iosClientId:
        '535683350376-4egh7vla1vf43qn2jisf1h0eiheshjl7.apps.googleusercontent.com',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyAWGzKJpX4Uj5rmXAOovdp6EVBUU2PiyO8',
    appId: '1:535683350376:windows:2ca9c6a33eb2ccfb33e0dd',
    messagingSenderId: '535683350376',
    projectId: 'sejulink',
    storageBucket: 'sejulink.firebasestorage.app',
    androidClientId:
        '535683350376-6d0ap1oklea36foqtusolhh6mller164.apps.googleusercontent.com',
    iosClientId:
        '535683350376-4egh7vla1vf43qn2jisf1h0eiheshjl7.apps.googleusercontent.com',
  );

  static const FirebaseOptions linux = FirebaseOptions(
    apiKey: 'AIzaSyAWGzKJpX4Uj5rmXAOovdp6EVBUU2PiyO8',
    appId: '1:535683350376:linux:2ca9c6a33eb2ccfb33e0dd',
    messagingSenderId: '535683350376',
    projectId: 'sejulink',
    storageBucket: 'sejulink.firebasestorage.app',
    androidClientId:
        '535683350376-6d0ap1oklea36foqtusolhh6mller164.apps.googleusercontent.com',
    iosClientId:
        '535683350376-4egh7vla1vf43qn2jisf1h0eiheshjl7.apps.googleusercontent.com',
  );

  static const FirebaseOptions fuchsia = FirebaseOptions(
    apiKey: 'AIzaSyAWGzKJpX4Uj5rmXAOovdp6EVBUU2PiyO8',
    appId: '1:535683350376:fuchsia:2ca9c6a33eb2ccfb33e0dd',
    messagingSenderId: '535683350376',
    projectId: 'sejulink',
    storageBucket: 'sejulink.firebasestorage.app',
  );
}
