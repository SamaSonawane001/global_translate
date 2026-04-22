// widgets/animated_icon_box.dart
// Floating pulse animation wrapper used around each page's main icon.

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AnimatedIconBox extends StatefulWidget {
  final IconData icon;
  final Color iconColor;
  final double iconSize;

  const AnimatedIconBox({
    super.key,
    required this.icon,
    this.iconColor = Colors.white,
    this.iconSize = 52,
  });

  @override
  State<AnimatedIconBox> createState() => _AnimatedIconBoxState();
}

class _AnimatedIconBoxState extends State<AnimatedIconBox>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _floatAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(begin: -8, end: 8).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _glowAnimation = Tween<double>(begin: 0.4, end: 0.9).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        return Transform.translate(
          offset: Offset(0, _floatAnimation.value),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer glow ring
              Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white
                      .withOpacity(_glowAnimation.value * 0.08),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.white
                          .withOpacity(_glowAnimation.value * 0.12),
                      blurRadius: 40,
                      spreadRadius: 10,
                    ),
                  ],
                ),
              ),

              // Mid ring
              Container(
                width: 104,
                height: 104,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white
                      .withOpacity(_glowAnimation.value * 0.10),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.20),
                    width: 1,
                  ),
                ),
              ),

              // Icon container
              Container(
                width: 82,
                height: 82,
                decoration: AppTheme.iconContainer,
                child: Icon(
                  widget.icon,
                  color: widget.iconColor,
                  size: widget.iconSize,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}