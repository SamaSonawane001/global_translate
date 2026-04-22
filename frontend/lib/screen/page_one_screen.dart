// page_one_screen.dart
// Onboarding Page 1 — "Translate Instantly"
// Features the translate icon with floating animation.

import 'package:flutter/material.dart';
import '../widgets/onboarding_page.dart';
import '../widgets/animated_icon_box.dart';

class PageOneScreen extends StatelessWidget {
  const PageOneScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return OnboardingPage(
      iconWidget: const AnimatedIconBox(
        icon: Icons.translate_rounded,
        iconColor: Colors.white,
        iconSize: 48,
      ),
      title: 'Translate\nInstantly',
      description:
          'Speak in your language and get an instant, accurate translation — no delays, no fuss.',
    );
  }
}
