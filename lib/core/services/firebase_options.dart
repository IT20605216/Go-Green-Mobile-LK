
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

  // Web config — update with real project-gogreen web app credentials if a web app is registered
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBGMj8lCwwU6Bl9SNsd4RbuKFvv-GG5DQQ',
    appId: '1:680494499310:web:PLACEHOLDER',
    messagingSenderId: '680494499310',
    projectId: 'project-gogreen',
    authDomain: 'project-gogreen.firebaseapp.com',
    databaseURL: 'https://project-gogreen-default-rtdb.firebaseio.com',
    storageBucket: 'project-gogreen.appspot.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBGMj8lCwwU6Bl9SNsd4RbuKFvv-GG5DQQ',
    appId: '1:680494499310:android:07c47bcfc4796f94a03aff',
    messagingSenderId: '680494499310',
    projectId: 'project-gogreen',
    databaseURL: 'https://project-gogreen-default-rtdb.firebaseio.com',
    storageBucket: 'project-gogreen.appspot.com',
  );

  // iOS config — add GoogleService-Info.plist to ios/ and update these values
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBGMj8lCwwU6Bl9SNsd4RbuKFvv-GG5DQQ',
    appId: '1:680494499310:ios:PLACEHOLDER',
    messagingSenderId: '680494499310',
    projectId: 'project-gogreen',
    databaseURL: 'https://project-gogreen-default-rtdb.firebaseio.com',
    storageBucket: 'project-gogreen.appspot.com',
    iosBundleId: 'com.example.gogreen',
  );

  // macOS config — add GoogleService-Info.plist to macos/ and update these values
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBGMj8lCwwU6Bl9SNsd4RbuKFvv-GG5DQQ',
    appId: '1:680494499310:ios:PLACEHOLDER',
    messagingSenderId: '680494499310',
    projectId: 'project-gogreen',
    databaseURL: 'https://project-gogreen-default-rtdb.firebaseio.com',
    storageBucket: 'project-gogreen.appspot.com',
    iosBundleId: 'com.example.gogreen',
  );
}
