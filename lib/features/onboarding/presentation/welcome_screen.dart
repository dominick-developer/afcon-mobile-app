import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/brand_widgets.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(fit: StackFit.expand, children: [
        const DecoratedBox(decoration: BoxDecoration(
          gradient: AppColors.welcomeGradient,
        )),
        SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 0),
              child: Row(children: const [
                Spacer(),
                LanguageMenu(),
              ]),
            ),
            const SizedBox(height: 9),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: const [
              BrandMark(size: 92),
              SizedBox(width: 12),
              BrandName(size: 31),
            ]),
            const SizedBox(height: 12),
            const Text(
              'One Africa. Three Nations. One Experience.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 15,
                fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 15),
            Expanded(
              child: Stack(fit: StackFit.expand, children: [
                Image.asset('assets/images/welcome_fans.jpg', fit: BoxFit.cover,
                  alignment: Alignment.topCenter),
                const DecoratedBox(decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0x11031A43),
                      Color(0xCC031A43)],
                    stops: [0, 0.48, 1],
                  ),
                )),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(19, 0, 19, 12),
                    child: WelcomePanel(
                      onStart: () => context.push('/register'),
                    ),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 10),
            const SocialDivider(label: 'or continue with', dark: true),
            const SizedBox(height: 11),
            const SocialRow(dark: true),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Text('Already have an account? ',
                  style: TextStyle(color: Colors.white, fontSize: 14)),
                TextButton(
                  onPressed: () => context.push('/login'),
                  child: const Text('Sign In', style: TextStyle(
                    color: AppColors.gold, fontSize: 14, fontWeight: FontWeight.w900)),
                ),
              ]),
            ),
            const BottomWaves(),
          ]),
        ),
      ]),
    );
  }
}

// ===== WELCOME PANEL — GLASSMORPHISM (BLUR) =====
class WelcomePanel extends StatelessWidget {
  final VoidCallback onStart;
  const WelcomePanel({super.key, required this.onStart});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(29),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(17, 20, 17, 18),
          decoration: BoxDecoration(
            // Transparent 33% — blur inaonekana
            color: const Color(0x55083165),
            borderRadius: BorderRadius.circular(29),
            border: Border.all(
              color: const Color(0xFF168CC0).withValues(alpha: 0.75),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.28),
                blurRadius: 18,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Welcome to', style: TextStyle(
              color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800,
            )),
            const SizedBox(height: 2),
            const Text('AFCON PAMOJA 2027', textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.gold, fontSize: 25,
                fontWeight: FontWeight.w900, letterSpacing: -0.6)),
            const SizedBox(height: 13),
            const Text('Football. Tourism. Business.\nAll in One App.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 17,
                height: 1.22, fontWeight: FontWeight.w600)),
            const SizedBox(height: 21),
            SizedBox(width: double.infinity, height: 59,
              child: ElevatedButton(
                onPressed: onStart,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  foregroundColor: AppColors.navy,
                  elevation: 0,
                  shape: const StadiumBorder(),
                ),
                child: const Row(mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Get Started', style: TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w900)),
                    SizedBox(width: 20),
                    Icon(Icons.arrow_forward_rounded, size: 25),
                  ],
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}