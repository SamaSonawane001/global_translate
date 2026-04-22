// page_three_screen.dart
// Onboarding Page 3 — "Live Call Translation"
// Features a call icon with floating animation and Get Started CTA.

import 'package:flutter/material.dart';
import '../widgets/onboarding_page.dart';
import '../widgets/animated_icon_box.dart';

class PageThreeScreen extends StatelessWidget {
  const PageThreeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return OnboardingPage(
      iconWidget: const AnimatedIconBox(
        icon: Icons.call_rounded,
        iconColor: Colors.white,
        iconSize: 46,
      ),
      title: 'Live Call\nTranslation',
      description:
          'Translate live phone calls in real-time while talking — break every language barrier.',
    );
  }
}
