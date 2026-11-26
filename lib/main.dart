import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'config/firebase_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final options = FirebaseConfig.currentPlatform;
  var firebaseReady = false;

  if (options != null) {
    try {
      await Firebase.initializeApp(options: options);
      firebaseReady = true;
    } catch (error) {
      debugPrint('Firebase başlatılamadı: $error');
    }
  }

  runApp(YanYanaApp(firebaseReady: firebaseReady));
}
