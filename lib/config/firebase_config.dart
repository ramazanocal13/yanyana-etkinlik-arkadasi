import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Firebase Console'dan alınan, gizli olmayan uygulama tanımlarını okur.
/// Değerler config/firebase.local.json dosyasından --dart-define ile verilir.
abstract final class FirebaseConfig {
  static const _apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const _projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const _senderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
  );
  static const _storageBucket = String.fromEnvironment(
    'FIREBASE_STORAGE_BUCKET',
  );
  static const _authDomain = String.fromEnvironment('FIREBASE_AUTH_DOMAIN');
  static const _measurementId = String.fromEnvironment(
    'FIREBASE_MEASUREMENT_ID',
  );

  static FirebaseOptions? get currentPlatform {
    final appId = kIsWeb
        ? const String.fromEnvironment('FIREBASE_WEB_APP_ID')
        : switch (defaultTargetPlatform) {
            TargetPlatform.android => const String.fromEnvironment(
              'FIREBASE_ANDROID_APP_ID',
            ),
            TargetPlatform.iOS => const String.fromEnvironment(
              'FIREBASE_IOS_APP_ID',
            ),
            TargetPlatform.macOS => const String.fromEnvironment(
              'FIREBASE_MACOS_APP_ID',
            ),
            TargetPlatform.windows => const String.fromEnvironment(
              'FIREBASE_WINDOWS_APP_ID',
            ),
            TargetPlatform.linux => const String.fromEnvironment(
              'FIREBASE_LINUX_APP_ID',
            ),
            TargetPlatform.fuchsia => '',
          };

    if (_apiKey.isEmpty ||
        _projectId.isEmpty ||
        _senderId.isEmpty ||
        appId.isEmpty) {
      return null;
    }

    return FirebaseOptions(
      apiKey: _apiKey,
      appId: appId,
      messagingSenderId: _senderId,
      projectId: _projectId,
      storageBucket: _storageBucket.isEmpty ? null : _storageBucket,
      authDomain: kIsWeb && _authDomain.isNotEmpty ? _authDomain : null,
      measurementId: _measurementId.isEmpty ? null : _measurementId,
    );
  }

  static const googleWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
  );
  static const googleIosClientId = String.fromEnvironment(
    'GOOGLE_IOS_CLIENT_ID',
  );
  static const googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue: String.fromEnvironment('GOOGLE_WEB_CLIENT_ID'),
  );
}
