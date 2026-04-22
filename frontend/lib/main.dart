// main.dart
// App entry point — applies Material 3 theme and launches onboarding.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import './screen/onboarding_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Full-screen immersive experience
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const GlobalTranslateApp());
}

class GlobalTranslateApp extends StatelessWidget {
  const GlobalTranslateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Global Translate',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,

      // ── Light Theme ────────────────────────────────────────────────
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF4F46E5),
        brightness: Brightness.light,
        fontFamily: 'SF Pro Display', // falls back to system sans-serif
      ),

      // ── Dark Theme ─────────────────────────────────────────────────
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF4F46E5),
        brightness: Brightness.dark,
        fontFamily: 'SF Pro Display',
      ),

      home: const OnboardingScreen(),
    );
  }
}