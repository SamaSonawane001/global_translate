// widgets/onboarding_page.dart
// Reusable layout widget shared by all three onboarding pages.
// Renders the glassmorphism card, icon, title, and description.

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class OnboardingPage extends StatelessWidget {
  /// The centered icon/illustration widget
  final Widget iconWidget;

  /// Main headline
  final String title;

  /// Supporting description
  final String description;

  const OnboardingPage({
    super.key,
    required this.iconWidget,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 44),
              decoration: AppTheme.glassCard,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Icon area
                  iconWidget,
                  const SizedBox(height: 36),

                  // Title
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: AppTheme.titleStyle,
                  ),
                  const SizedBox(height: 16),

                  // Description
                  Text(
                    description,
                    textAlign: TextAlign.center,
                    style: AppTheme.subtitleFaded,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
