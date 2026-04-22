// page_two_screen.dart
// Onboarding Page 2 — "Voice Translation"
// Features a microphone icon with a ripple/pulse animation effect.

import 'package:flutter/material.dart';
import '../widgets/onboarding_page.dart';
import '../theme/app_theme.dart';

class PageTwoScreen extends StatelessWidget {
  const PageTwoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return OnboardingPage(
      iconWidget: const _MicPulseWidget(),
      title: 'Voice\nTranslation',
      description:
          'Real-time voice to voice translation across languages — just speak and we handle the rest.',
    );
  }
}

// ─── Microphone with ripple pulse animation ─────────────────────────────────

class _MicPulseWidget extends StatefulWidget {
  const _MicPulseWidget();

  @override
  State<_MicPulseWidget> createState() => _MicPulseWidgetState();
}

class _MicPulseWidgetState extends State<_MicPulseWidget>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _floatController;

  late Animation<double> _pulse1;
  late Animation<double> _pulse2;
  late Animation<double> _pulseOpacity1;
  late Animation<double> _pulseOpacity2;
  late Animation<double> _float;

  @override
  void initState() {
    super.initState();

    // Ripple pulse
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();

    _pulse1 = Tween<double>(begin: 0.8, end: 1.5).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
      ),
    );
    _pulse2 = Tween<double>(begin: 0.8, end: 1.5).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
      ),
    );
    _pulseOpacity1 = Tween<double>(begin: 0.5, end: 0.0).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
      ),
    );
    _pulseOpacity2 = Tween<double>(begin: 0.4, end: 0.0).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
      ),
    );

    // Float
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);

    _float = Tween<double>(begin: -8, end: 8).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_pulseController, _floatController]),
      builder: (_, __) {
        return Transform.translate(
          offset: Offset(0, _float.value),
          child: SizedBox(
            width: 140,
            height: 140,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Ripple 2 (outer)
                Transform.scale(
                  scale: _pulse2.value,
                  child: Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(_pulseOpacity2.value),
                    ),
                  ),
                ),

                // Ripple 1 (inner)
                Transform.scale(
                  scale: _pulse1.value,
                  child: Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(_pulseOpacity1.value),
                    ),
                  ),
                ),

                // Icon container
                Container(
                  width: 82,
                  height: 82,
                  decoration: AppTheme.iconContainer,
                  child: const Icon(
                    Icons.mic_rounded,
                    color: Colors.white,
                    size: 44,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
