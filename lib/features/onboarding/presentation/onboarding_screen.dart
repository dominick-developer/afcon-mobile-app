import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/storage/preferences.dart';
import '../../../core/constants/images.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _S();
}

class _S extends State<OnboardingScreen> {
  final _controller = PageController();
  int _current = 0;

  final _pages = const [
    _OnboardingData(
      image: AppImages.onboardingWelcome,
      tag: 'KARIBU',
      title: 'AFCON 2027\nIko Hapa',
      description: 'Fuatilia kila mechi, kila bao, kila hisia. Moja kwa moja kutoka uwanjani.',
      accent: Color(0xFF00E676),
    ),
    _OnboardingData(
      image: AppImages.onboardingExplore,
      tag: 'GUNDUA',
      title: 'Afrika\nMashariki',
      description: 'Tembelea Tanzania, Kenya, na Uganda. Tafuta hoteli, vivutio, na huduma halisi.',
      accent: Color(0xFFFFD600),
    ),
    _OnboardingData(
      image: AppImages.onboardingBusiness,
      tag: 'UNGANISHA',
      title: 'Biashara\nYako',
      description: 'Uza bidhaa, toa huduma, na kukutana na mashabiki milioni kote Afrika.',
      accent: Color(0xFF7C4DFF),
    ),
  ];

  Future<void> _finish() async {
    try {
      await AppPreferences.setOnboarded(true);
      if (mounted) context.go('/language');
    } catch (e) {
      debugPrint('Onboarding finish error: $e');
      if (mounted) context.go('/language');
    }
  }

  void _next() {
    if (_current < _pages.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final page = _pages[_current];
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Stack(
        children: [
          // ============ 1. PAGEVIEW AT BOTTOM — handles swipe ============
          // Transparent PageView. Handles horizontal swipe gestures.
          PageView.builder(
            controller: _controller,
            onPageChanged: (i) => setState(() => _current = i),
            itemCount: _pages.length,
            itemBuilder: (_, __) => const SizedBox.expand(),
          ),

          // ============ 2. BACKGROUND IMAGE (ignores taps) ============
          IgnorePointer(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              child: SizedBox(
                key: ValueKey(_current),
                child: CachedNetworkImage(
                  imageUrl: page.image,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  placeholder: (_, __) => Container(color: AppColors.surface),
                  errorWidget: (_, __, ___) => Container(color: AppColors.surface),
                ),
              ),
            ),
          ),

          // ============ 3. GRADIENT OVERLAY (ignores taps) ============
          IgnorePointer(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.bgDark.withValues(alpha: 0.3),
                    AppColors.bgDark.withValues(alpha: 0.85),
                    AppColors.bgDark,
                  ],
                  stops: const [0.0, 0.55, 0.85],
                ),
              ),
            ),
          ),

          // ============ 4. SKIP BUTTON (tappable, top-right) ============
          Positioned(
            top: 50, right: 20,
            child: SafeArea(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: _finish,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                    ),
                    child: const Text(
                      'Ruka',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ============ 5. CONTENT + NEXT BUTTON (tappable, bottom) ============
          Positioned(
            left: 0, right: 0, bottom: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Tag pill
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Container(
                        key: ValueKey('tag$_current'),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [
                            page.accent,
                            page.accent.withValues(alpha: 0.6),
                          ]),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          page.tag,
                          style: const TextStyle(
                            color: AppColors.bgDark,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Title
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Text(
                        page.title,
                        key: ValueKey('title$_current'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 42,
                          fontWeight: FontWeight.w900,
                          height: 1.0,
                          letterSpacing: -1,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Description
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Text(
                        page.description,
                        key: ValueKey('desc$_current'),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.75),
                          fontSize: 15,
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Dots + Next button row
                    Row(
                      children: [
                        // Dots indicator
                        Row(
                          children: List.generate(_pages.length, (i) {
                            final active = i == _current;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              margin: const EdgeInsets.only(right: 6),
                              height: 6,
                              width: active ? 28 : 6,
                              decoration: BoxDecoration(
                                color: active
                                    ? page.accent
                                    : Colors.white.withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            );
                          }),
                        ),
                        const Spacer(),

                        // NEXT BUTTON — tappable
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: _next,
                            borderRadius: BorderRadius.circular(32),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 16),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(colors: [
                                  page.accent,
                                  page.accent.withValues(alpha: 0.7),
                                ]),
                                borderRadius: BorderRadius.circular(32),
                                boxShadow: [
                                  BoxShadow(
                                    color: page.accent.withValues(alpha: 0.4),
                                    blurRadius: 20,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _current < _pages.length - 1
                                        ? 'Endelea'
                                        : 'Anza Sasa',
                                    style: const TextStyle(
                                      color: AppColors.bgDark,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Icons.arrow_forward_rounded,
                                    color: AppColors.bgDark,
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingData {
  final String image, tag, title, description;
  final Color accent;
  const _OnboardingData({
    required this.image,
    required this.tag,
    required this.title,
    required this.description,
    required this.accent,
  });
}