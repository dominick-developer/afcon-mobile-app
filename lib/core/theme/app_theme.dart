import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final base = ThemeData.light(useMaterial3: true);
    final textTheme = GoogleFonts.plusJakartaSansTextTheme(base.textTheme);

    return base.copyWith(
      colorScheme: const ColorScheme.light(
        primary: AppColors.green,
        secondary: AppColors.gold,
        surface: AppColors.surface,
        error: AppColors.error,
      ),
      textTheme: textTheme.copyWith(
        displayLarge: textTheme.displayLarge?.copyWith(
          fontWeight: FontWeight.w900, fontSize: 48,
          color: AppColors.ink, letterSpacing: -2, height: 0.95),
        displayMedium: textTheme.displayMedium?.copyWith(
          fontWeight: FontWeight.w900, fontSize: 40,
          color: AppColors.ink, letterSpacing: -1.5, height: 1.0),
        displaySmall: textTheme.displaySmall?.copyWith(
          fontWeight: FontWeight.w900, fontSize: 34,
          color: AppColors.ink, letterSpacing: -1, height: 1.05),
        headlineLarge: textTheme.headlineLarge?.copyWith(
          fontWeight: FontWeight.w900, fontSize: 32,
          color: AppColors.ink, letterSpacing: -1),
        headlineMedium: textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w900, fontSize: 28,
          color: AppColors.ink, letterSpacing: -0.8),
        headlineSmall: textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w800, fontSize: 24,
          color: AppColors.ink),
        titleLarge: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w900, fontSize: 22,
          color: AppColors.ink, letterSpacing: -0.5),
        titleMedium: textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w800, fontSize: 18,
          color: AppColors.ink),
        titleSmall: textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w800, fontSize: 16,
          color: AppColors.ink),
        bodyLarge: textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.w600, fontSize: 16,
          color: AppColors.ink, height: 1.5),
        bodyMedium: textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w500, fontSize: 15,
          color: AppColors.ink, height: 1.5),
        bodySmall: textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.w500, fontSize: 13,
          color: AppColors.textSecondary),
        labelLarge: textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 0.3),
        labelMedium: textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w800, fontSize: 13, letterSpacing: 0.5),
        labelSmall: textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1),
      ),
      scaffoldBackgroundColor: AppColors.pale,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.pale,
        foregroundColor: AppColors.ink,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: AppColors.ink, size: 26),
        titleTextStyle: TextStyle(
          fontSize: 26, fontWeight: FontWeight.w900,
          color: AppColors.ink, letterSpacing: -1,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.green,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(57),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
          elevation: 0,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: const BorderSide(color: AppColors.borderStrong, width: 1.4),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: const BorderSide(color: AppColors.green, width: 1.6),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
        hintStyle: const TextStyle(color: AppColors.textTertiary, fontSize: 15),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AppColors.border, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: AppColors.primarySoft,
        height: 84,
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: AppColors.green, size: 30);
          }
          return const IconThemeData(color: AppColors.textTertiary, size: 28);
        }),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
    );
  }

  static ThemeData get dark => light;
}