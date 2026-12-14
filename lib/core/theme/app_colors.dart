import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ===== BRAND COLORS =====
  static const Color navy = Color(0xFF06245C);
  static const Color deepNavy = Color(0xFF031A43);
  static const Color navyDark = Color(0xFF031A43); // New alias
  static const Color green = Color(0xFF079B62);
  static const Color gold = Color(0xFFFFC400);
  static const Color ink = Color(0xFF172344);
  static const Color pale = Color(0xFFFAFBFF);

  // ===== DERIVED =====
  static const Color primary = green;
  static const Color primaryDark = Color(0xFF056E45);
  static const Color primarySoft = Color(0xFFD1F5E5);
  static const Color secondary = gold;
  static const Color secondaryDark = Color(0xFFCC9D00);
  static const Color secondarySoft = Color(0xFFFFF3CC);
  static const Color accent = Color(0xFF0878D1);
  static const Color teal = Color(0xFF00A9B7);
  static const Color cyan = Color(0xFF00B8D9);
  static const Color violet = Color(0xFF8B5CF6);

  // ===== SURFACES =====
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF0F2FA);
  static const Color border = Color(0xFFDDE2F0);
  static const Color borderStrong = Color(0xFFDCE2F1);
  static const Color paleSurface = Color(0xFFF8FAFC); // New alias for light background

  // ===== TEXT =====
  static const Color textPrimary = ink;
  static const Color textSecondary = Color(0xFF6C7590);
  static const Color textTertiary = Color(0xFF77819E);
  static const Color textOnPrimary = Colors.white;

  // ===== STATUS =====
  static const Color live = Color(0xFFFF2D55);
  static const Color success = Color(0xFF079B62);
  static const Color warning = Color(0xFFFFC400);
  static const Color error = Color(0xFFFF6B6B);
  static const Color info = Color(0xFF0878D1);

  // ===== NEW PASTEL COLORS (For Dashboard Quick Actions) =====
  static const Color pastelBlue = Color(0xFFE0F2FE);
  static const Color pastelGreen = Color(0xFFDCFCE7);
  static const Color pastelOrange = Color(0xFFFEF3C7);
  static const Color pastelPurple = Color(0xFFF3E8FF);
  static const Color pastelPink = Color(0xFFFCE7F3);

  // ===== LEGACY =====
  static const Color bgLight = Color(0xFFFAFBFF);
  static const Color bgLight2 = Color(0xFFF0F2FA);
  static const Color bgDark = Color(0xFF031A43);
  static const Color bgDark2 = Color(0xFF06245C);
  static const Color surfaceDark = Color(0xFF06245C);
  static const Color surfaceCard = Color(0xFFFFFFFF);
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color grey50 = Color(0xFFF8FAFC);
  static const Color grey100 = Color(0xFFF1F5F9);
  static const Color grey400 = Color(0xFF94A3B8);
  static const Color grey700 = Color(0xFF475569);
  static const Color grey900 = Color(0xFF0F172A);
  static const Color primaryLight = Color(0xFF4ADE80);
  static const Color accentOrange = Color(0xFFFF6B00);

  // ===== GRADIENTS =====
  static const LinearGradient welcomeGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF075CA5), Color(0xFF052A68), Color(0xFF031A43)],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00A9B7), Color(0xFF0878D1), Color(0xFF079B62)],
  );

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF079B62), Color(0xFF056E45)],
  );

  static const LinearGradient blueGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0878D1), Color(0xFF075CA5)],
  );

  static const LinearGradient coralGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF8E8E), Color(0xFFFF6B6B)],
  );

  static const LinearGradient sunsetGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFC400), Color(0xFFFF9500)],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFC400), Color(0xFFFF9500)],
  );

  static const LinearGradient violetGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF8B5CF6), Color(0xFF6366F1)],
  );

  static const LinearGradient tealGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00A9B7), Color(0xFF00B8D9)],
  );

  static const LinearGradient vibrantGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00A9B7), Color(0xFF0878D1), Color(0xFF079B62)],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFFFF), Color(0xFFFAFBFF)],
  );

  static const LinearGradient softBgGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFAFBFF), Color(0xFFF0F5FF), Color(0xFFFAFBFF)],
  );

  // ===== SHADOWS =====
  static List<BoxShadow> softShadow({Color? color}) => [
    BoxShadow(
      color: (color ?? navy).withValues(alpha: 0.10),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Color(0xFF06245C).withValues(alpha: 0.08),
      blurRadius: 24,
      offset: const Offset(0, 4),
    ),
    BoxShadow(
      color: Color(0xFF06245C).withValues(alpha: 0.04),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> heroShadow = [
    BoxShadow(
      color: Color(0xFF031A43).withValues(alpha: 0.2),
      blurRadius: 40,
      offset: const Offset(0, 20),
    ),
  ];

  static List<BoxShadow> boldGlow(Color color) => [
    BoxShadow(
      color: color.withValues(alpha: 0.35),
      blurRadius: 24,
      spreadRadius: 2,
    ),
  ];
}