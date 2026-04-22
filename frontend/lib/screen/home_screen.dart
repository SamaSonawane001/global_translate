import 'package:flutter/material.dart';
import 'chat_screen.dart';
import 'text_translate_screen.dart';
import 'voice_translator_screen.dart';
import 'login_screen.dart';
import '../services/auth_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1C4D),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF2B80F6), Color(0xFF0F1C4D)],
                  ),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                  child: Column(
                    children: [
                      const _Header(),
                      const SizedBox(height: 18),
                      _FeatureGrid(
                        onTextTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const TextTranslateScreen(),
                            ),
                          );
                        },
                        onVoiceTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const VoiceTranslatorScreen(),
                            ),
                          );
                        },
                        onAiChatTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const ChatScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            _BottomBar(
              onChatTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const ChatScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        Icon(Icons.g_translate_rounded, color: Colors.white, size: 36),
        SizedBox(height: 6),
        Text(
          'LinguaCall',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _FeatureGrid extends StatelessWidget {
  final VoidCallback onTextTap;
  final VoidCallback onVoiceTap;
  final VoidCallback onAiChatTap;
  const _FeatureGrid({
    required this.onTextTap,
    required this.onVoiceTap,
    required this.onAiChatTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF162349).withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF2A3B6B)),
      ),
      child: Column(
        children: [
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.06,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _FeatureCard(
                icon: Icons.translate_rounded,
                title: 'Text\nTranslate',
                onTap: onTextTap,
              ),
              _FeatureCard(
                icon: Icons.mic_rounded,
                title: 'Voice Mode',
                onTap: onVoiceTap,
              ),
              _FeatureCard(
                icon: Icons.forum_rounded,
                title: 'Conversation\nMode',
                onTap: onAiChatTap,
              ),
              const _FeatureCard(
                icon: Icons.camera_alt_rounded,
                title: 'Camera\nTranslate',
              ),
            ],
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: 130,
              child: _FeatureCard(
                icon: Icons.phone_rounded,
                title: 'Live Call',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback? onTap;
  const _FeatureCard({required this.icon, required this.title, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF1B2A55),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF2C3E72)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFF223668),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: const Color(0xFF58A8FF), size: 20),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFFDAE7FF),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  height: 1.14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.onChatTap});
  final VoidCallback onChatTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 78,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          const Icon(Icons.home_rounded, color: Color(0xFF4E9CEE), size: 24),
          IconButton(
            onPressed: () async {
              await AuthService.logout();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            icon: const Icon(Icons.logout, color: Color(0xFFA3AFBC), size: 23),
          ),
          IconButton(
            onPressed: onChatTap,
            icon: const Icon(Icons.chat_bubble_outline_rounded, color: Color(0xFFA3AFBC), size: 23),
          ),
          const Icon(Icons.person_outline_rounded, color: Color(0xFFA3AFBC), size: 24),
        ],
      ),
    );
  }
}