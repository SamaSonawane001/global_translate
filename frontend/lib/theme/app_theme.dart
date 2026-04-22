// theme/app_theme.dart
// Centralized design tokens — colors, gradients, and text styles
// for the Global Translate onboarding flow.

import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  // ─── Brand colors ──────────────────────────────────────────────────────
  static const Color indigoDeep   = Color(0xFF3730A3); // indigo-800
  static const Color indigoBright = Color(0xFF4F46E5); // indigo-600
  static const Color purpleMid    = Color(0xFF7C3AED); // violet-600
  static const Color purpleLight  = Color(0xFF9333EA); // purple-600
  static const Color accentPurple = Color(0xFFA855F7); // purple-500

  // ─── Background gradient ───────────────────────────────────────────────
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF312E81), // indigo-900
      Color(0xFF4C1D95), // violet-900
      Color(0xFF6B21A8), // purple-800
    ],
    stops: [0.0, 0.55, 1.0],
  );

  // ─── Glassmorphism card decoration ────────────────────────────────────
  static BoxDecoration get glassCard => BoxDecoration(
        color: Colors.white.withOpacity(0.10),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: Colors.white.withOpacity(0.20),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.18),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
        ],
      );

  // ─── Icon container decoration ────────────────────────────────────────
  static BoxDecoration get iconContainer => BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white.withOpacity(0.30),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      );

  // ─── Typography ────────────────────────────────────────────────────────
  static const TextStyle titleStyle = TextStyle(
    color: Colors.white,
    fontSize: 34,
    fontWeight: FontWeight.w800,
    height: 1.15,
    letterSpacing: -0.5,
  );

  static const TextStyle subtitleStyle = TextStyle(
    color: Colors.white,
    fontSize: 16.5,
    fontWeight: FontWeight.w400,
    height: 1.6,
    letterSpacing: 0.1,
  );

  static TextStyle get subtitleFaded => subtitleStyle.copyWith(
        color: Colors.white.withOpacity(0.70),
      );
}