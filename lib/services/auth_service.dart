import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../config/firebase_config.dart';

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();
  static Future<void>? _googleInitialization;

  FirebaseAuth get _auth => FirebaseAuth.instance;
  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signInWithGoogle() async {
    if (Firebase.apps.isEmpty) {
      throw StateError(
        'Firebase ayarları eklenmeden Google girişi kullanılamaz.',
      );
    }

    if (kIsWeb) {
      final provider = GoogleAuthProvider();
      final credential = await _auth.signInWithPopup(provider);
      await _saveUserProfile(credential.user!);
      return credential;
    }

    if (defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux) {
      throw UnsupportedError(
        'Google ile giriş Android, iOS ve web için ayarlandı. Bilgisayarda demo modunu kullanabilirsin.',
      );
    }

    await _ensureGoogleInitialized();

    final googleUser = await GoogleSignIn.instance.authenticate();
    final idToken = googleUser.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw StateError(
        'Google girişinden kimlik doğrulama belirteci alınamadı.',
      );
    }

    final credential = GoogleAuthProvider.credential(idToken: idToken);
    final userCredential = await _auth.signInWithCredential(credential);
    final user = userCredential.user;
    if (user != null) await _saveUserProfile(user);
    return userCredential;
  }

  Future<void> _saveUserProfile(User user) async {
    final profile = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid);
    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final snapshot = await transaction.get(profile);
      final data = <String, dynamic>{
        'uid': user.uid,
        'displayName': user.displayName ?? 'YanYana kullanıcısı',
        'email': user.email ?? '',
        'photoUrl': user.photoURL,
        'lastSeenAt': FieldValue.serverTimestamp(),
      };
      if (!snapshot.exists) data['createdAt'] = FieldValue.serverTimestamp();
      transaction.set(profile, data, SetOptions(merge: true));
    });
  }

  Future<void> signOut() async {
    if (Firebase.apps.isEmpty) return;
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.macOS)) {
      await _ensureGoogleInitialized();
      await GoogleSignIn.instance.signOut();
    }
    await _auth.signOut();
  }

  Future<void> _ensureGoogleInitialized() =>
      _googleInitialization ??= GoogleSignIn.instance.initialize(
        clientId: FirebaseConfig.googleIosClientId.isEmpty
            ? null
            : FirebaseConfig.googleIosClientId,
        serverClientId: FirebaseConfig.googleServerClientId.isEmpty
            ? null
            : FirebaseConfig.googleServerClientId,
      );
}
