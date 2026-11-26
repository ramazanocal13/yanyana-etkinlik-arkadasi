import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'data/demo_workspace.dart';
import 'screens/auth_screen.dart';
import 'screens/home_shell.dart';
import 'services/auth_service.dart';

abstract final class AppColors {
  static const canvas = Color(0xFFF5F5EF);
  static const paper = Color(0xFFFFFEFB);
  static const ink = Color(0xFF1E3028);
  static const muted = Color(0xFF748078);
  static const green = Color(0xFF32745A);
  static const greenDark = Color(0xFF205940);
  static const greenPale = Color(0xFFE6EFE8);
  static const lime = Color(0xFFD9F071);
  static const orange = Color(0xFFF0A26F);
  static const line = Color(0xFFE6E8E0);
}

class YanYanaApp extends StatelessWidget {
  const YanYanaApp({super.key, required this.firebaseReady});

  final bool firebaseReady;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'YanYana',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.canvas,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.green,
        primary: AppColors.green,
        surface: AppColors.paper,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.canvas,
        foregroundColor: AppColors.ink,
        elevation: 0,
        centerTitle: false,
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: AppColors.ink,
          fontWeight: FontWeight.w800,
          letterSpacing: -1.3,
        ),
        headlineMedium: TextStyle(
          color: AppColors.ink,
          fontWeight: FontWeight.w800,
          letterSpacing: -.8,
        ),
        titleLarge: TextStyle(
          color: AppColors.ink,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: TextStyle(
          color: AppColors.ink,
          fontWeight: FontWeight.w700,
        ),
        bodyLarge: TextStyle(color: AppColors.ink),
        bodyMedium: TextStyle(color: AppColors.muted),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.paper,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        hintStyle: const TextStyle(color: AppColors.muted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.green, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.green,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
    ),
    home: AppGate(firebaseReady: firebaseReady),
  );
}

class AppGate extends StatefulWidget {
  const AppGate({super.key, required this.firebaseReady});

  final bool firebaseReady;

  @override
  State<AppGate> createState() => _AppGateState();
}

class _AppGateState extends State<AppGate> {
  bool _demoMode = false;

  void _leaveDemo() => setState(() => _demoMode = false);

  @override
  Widget build(BuildContext context) {
    if (_demoMode) {
      return HomeShell(
        demoMode: true,
        userId: DemoWorkspace.demoUserId,
        userName: DemoWorkspace.demoUserName,
        onSignOut: () async => _leaveDemo(),
      );
    }

    if (!widget.firebaseReady || Firebase.apps.isEmpty) {
      return AuthScreen(
        firebaseReady: false,
        onDemo: () => setState(() => _demoMode = true),
      );
    }

    return StreamBuilder<User?>(
      stream: AuthService.instance.authStateChanges,
      builder: (context, snapshot) {
        final user = snapshot.data;
        if (snapshot.connectionState == ConnectionState.waiting &&
            user == null) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: AppColors.green),
            ),
          );
        }
        if (user == null) {
          return AuthScreen(
            firebaseReady: true,
            onDemo: () => setState(() => _demoMode = true),
          );
        }
        return HomeShell(
          demoMode: false,
          userId: user.uid,
          userName: user.displayName ?? 'YanYana kullanıcısı',
          userEmail: user.email,
          userPhotoUrl: user.photoURL,
          onSignOut: AuthService.instance.signOut,
        );
      },
    );
  }
}
