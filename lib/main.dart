import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/push/push_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase é opcional no primeiro boot: se os arquivos de plataforma ainda
  // não foram gerados (ver README › passos), o app roda sem push em vez de
  // travar. Depois de `flutterfire configure`, o push passa a funcionar.
  try {
    await Firebase.initializeApp();
    FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);
  } catch (e) {
    debugPrint('[boot] Firebase não inicializado ainda: $e');
  }

  runApp(const ProviderScope(child: PvaiApp()));
}
