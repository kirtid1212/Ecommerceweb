import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCkLy-1i2J-x7LYF9Nxe718P0i_qHDhZ7s',
    appId: '1:542999047624:web:27eaecacc13f1618cae4fd',
    messagingSenderId: '542999047624',
    projectId: 'ecommerce-50fcd',
    authDomain: 'ecommerce-50fcd.firebaseapp.com',
    databaseURL: 'https://ecommerce-50fcd.firebaseio.com',
    storageBucket: 'ecommerce-50fcd.firebasestorage.app',
  );

  static FirebaseOptions get currentPlatform {
    return web;
  }
}