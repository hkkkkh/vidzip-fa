import 'package:flutter/material.dart';

/// Colours sampled from the original app's Play screenshots and launcher
/// icon (no invented palette):
///  - brand green #4CAF50 (icon background, outer green)
///  - dark screen background #080C06
///  - dark card #10210C (with #12170F variant)
///  - light-green accent #A5D498 (pill buttons, selected pills)
///  - bright green #6CEB71 (progress / accents)
class AppColors {
  static const brand = Color(0xFF4CAF50);
  static const brandDark = Color(0xFF4DB151);
  static const accentLight = Color(0xFFA5D498);
  static const brightGreen = Color(0xFF6CEB71);
  static const darkBg = Color(0xFF080C06);
  static const darkCard = Color(0xFF10210C);
  static const darkCard2 = Color(0xFF12170F);
  static const darkDivider = Color(0xFF2A3A24);

  static const lightBg = Color(0xFFF7F9F4);
  static const lightCard = Color(0xFFFFFFFF);
  static const lightCardGreen = Color(0xFFEAF5E6);
}

ThemeData buildTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.brand,
    brightness: brightness,
    primary: AppColors.brand,
    secondary: AppColors.accentLight,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    brightness: brightness,
    scaffoldBackgroundColor:
        isDark ? AppColors.darkBg : AppColors.lightBg,
    cardColor: isDark ? AppColors.darkCard : AppColors.lightCard,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontFamily: 'Vazirmatn',
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: isDark ? Colors.white : Colors.black87,
      ),
      iconTheme: IconThemeData(
        color: isDark ? Colors.white70 : Colors.black54,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.accentLight,
        foregroundColor: const Color(0xFF10210C),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 13),
        textStyle: const TextStyle(
          fontFamily: 'Vazirmatn',
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: const StadiumBorder(),
        side: BorderSide(
          color: isDark ? Colors.white38 : Colors.black26,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
        textStyle: const TextStyle(
          fontFamily: 'Vazirmatn',
          fontSize: 14,
        ),
      ),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: isDark ? AppColors.accentLight : AppColors.brand,
      unselectedLabelColor: isDark ? Colors.white54 : Colors.black54,
      indicatorColor: isDark ? AppColors.accentLight : AppColors.brand,
      labelStyle: const TextStyle(
        fontFamily: 'Vazirmatn',
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelStyle: const TextStyle(
        fontFamily: 'Vazirmatn',
        fontSize: 14,
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: isDark ? AppColors.darkCard2 : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: isDark ? AppColors.darkCard : Colors.black87,
      contentTextStyle: const TextStyle(fontFamily: 'Vazirmatn'),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.brightGreen,
    ),
  );
}
