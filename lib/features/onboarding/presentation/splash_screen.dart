import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/storage/preferences.dart';
import '../../authentication/data/auth_repository.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _S();
}

class _S extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _go();
  }

  Future<void> _go() async {
    await Future.delayed(const Duration(milliseconds: 2000));
    if (!mounted) return;
    if (!await AppPreferences.isOnboarded()) {
      if (mounted) context.go('/welcome');
      return;
    }
    final logged = await AuthRepository().isLoggedIn();
    if (!logged) {
      if (mounted) context.go('/welcome');
      return;
    }
    try {
      // Timeout ya sekunde 5 — usikae milele kama backend imelala
      final user = await AuthRepository()
          .me()
          .timeout(const Duration(seconds: 5));
      if (mounted) context.go(user.dashboardDestination);
    } catch (_) {
      // Kama token expired au network error → login upya
      if (mounted) context.go('/welcome');
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.welcomeGradient),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.gold, width: 2.5),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF00A9B7),
                      Color(0xFF0878D1),
                      Color(0xFF079B62)
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 20),
                  ],
                ),
                child: const Icon(Icons.emoji_events_rounded,
                    color: AppColors.gold, size: 68),
              )
                  .animate()
                  .fadeIn(duration: 600.ms)
                  .scaleXY(
                      begin: 0.5,
                      end: 1.0,
                      curve: Curves.elasticOut,
                      duration: 900.ms),
              const SizedBox(height: 32),
              const Text('AFCON PAMOJA',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                      ))
                  .animate()
                  .fadeIn(delay: 400.ms, duration: 800.ms),
              const Text('2027',
                      style: TextStyle(
                        color: AppColors.gold,
                        fontSize: 44,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 6,
                      ))
                  .animate()
                  .fadeIn(delay: 600.ms, duration: 800.ms),
              const SizedBox(height: 8),
              const Text('One Africa. Three Nations. One Experience.',
                      style: TextStyle(color: Colors.white70, fontSize: 12))
                  .animate()
                  .fadeIn(delay: 900.ms),
              const SizedBox(height: 48),
              const SizedBox(
                      width: 32,
                      height: 32,
                      child: CircularProgressIndicator(
                          color: AppColors.gold, strokeWidth: 3))
                  .animate()
                  .fadeIn(delay: 1200.ms),
            ],
          ),
        ),
      ),
    );
  }
}