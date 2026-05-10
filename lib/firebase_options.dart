// Configuracion de Firebase para cada plataforma
// Este archivo es generado automaticamente por la CLI de FlutterFire
// Sigue las instrucciones del README para generarlo con tu proyecto real

// INSTRUCCIONES PARA GENERAR ESTE ARCHIVO:
// 1. Instala la CLI de FlutterFire:
//    dart pub global activate flutterfire_cli
// 2. Ejecuta en la raiz del proyecto:
//    flutterfire configure --project=TU_PROYECTO_DE_FIREBASE
// 3. Selecciona las plataformas (Android, iOS)
// 4. El archivo firebase_options.dart se genera automaticamente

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
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions no tiene soporte para esta plataforma.',
        );
    }
  }

  // Reemplaza estos valores con los de tu consola de Firebase
  // Los encuentras en: Configuracion del proyecto > Tus apps
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'TU_API_KEY',
    appId: 'TU_APP_ID',
    messagingSenderId: 'TU_SENDER_ID',
    projectId: 'TU_PROJECT_ID',
    storageBucket: 'TU_PROJECT_ID.appspot.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDxmhJy5C1ZVVqoV9wWACGvyuP_AWVCDn0',
    appId: '1:1005989534109:android:ff8d7fa877410144c97774',
    messagingSenderId: '1005989534109',
    projectId: 'focustrak-43a82',
    storageBucket: 'focustrak-43a82.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'TU_API_KEY_IOS',
    appId: 'TU_APP_ID_IOS',
    messagingSenderId: 'TU_SENDER_ID',
    projectId: 'TU_PROJECT_ID',
    storageBucket: 'TU_PROJECT_ID.appspot.com',
    iosClientId: 'TU_IOS_CLIENT_ID',
    iosBundleId: 'com.focustrack.app',
  );
}