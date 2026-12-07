import 'package:flutter/material.dart';

/// Central app colors/gradients (inspired by the provided Dribbble design).
class AppColors {
  const AppColors._();

  // Main gradient colors - Soft pastel lavender & iridescent glassmorphism
  static const Color backgroundTop = Color(0xFFB8C0FF); // Periwinkle blue
  static const Color backgroundBottom = Color(0xFFF8F9FA); // Light misty off-white
  static const Color backgroundGradientStart = Color(0xFFC8B6FF);
  static const Color backgroundGradientEnd = Color(0xFFF3F0FF);

  // Iridescent 3D accent colors
  static const Color iridescentCyan = Color(0xFF80FFDB);
  static const Color iridescentPink = Color(0xFFF0FACC);
  static const Color iridescentViolet = Color(0xFF9B5DE5);

  // Glassmorphism colors
  static const Color glassBackground = Color(0xFFFFFBFB); // Slightly off-white for glass
  static const Color glassBorder = Color(0xFFFFFFFF); // White border
  static const Color glassSurface = Color(0x88FFFFFF); // rgba(255, 255, 255, 0.55)

  // Text colors
  static const Color textDarkSlate = Color(0xFF1E1E2E);
  static const Color textMutedGray = Color(0xFF6C6C80);
  static const Color textWhite = Colors.white;
  static const Color textOnGradient = Colors.white;

  // States
  static const Color cheapestBadge = Color(0xFF80FFDB); // Cyan for "Cheapest"
  static const Color cheapestCardBorder = Color(0xFF80FFDB);

  // Gradients
  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [Color(0xFFB8C0FF), Color(0xFFC8B6FF), Color(0xFFF3F0FF), Color(0xFFFBFAFA)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF80FFDB), Color(0xFF9B5DE5), Color(0xFFF0FACC)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFFFFFFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient iridescentBorderGradient = LinearGradient(
    colors: [Color(0xFF80FFDB), Color(0xFF9B5DE5), Color(0xFFF0FACC)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Iridescent shimmer gradient for pulsing effects
  static const List<Color> iridescentShimmer = [
    Color(0xFF80FFDB),
    Color(0xFF9B5DE5),
    Color(0xFFF0FACC),
    Color(0xFF80FFDB),
  ];

  // AppBar gradient
  static const LinearGradient appBarGradient = LinearGradient(
    colors: [Color(0xFFB8C0FF), Color(0xFFC8B6FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Card shadow color with glass effect
  static const Color cardShadow = Color(0x1A000000);

  // Bottom bar background
  static const Color bottomBarBackground = Color(0xFFFFFFFF);
  static const Color bottomBarSurface = Color(0x88FFFFFF);

  // Error/alert colors
  static const Color errorStateBackground = Color(0xFFF3F0FF);

  // Gradients for specific screens
  static const LinearGradient errorBackgroundGradient = LinearGradient(
    colors: [Color(0xFFF3F0FF), Color(0xFFFBFAFA)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient scanningGradient = LinearGradient(
    colors: [Color(0xFFB8C0FF), Color(0xFFC8B6FF), Color(0xFFF3F0FF), Color(0xFFFBFAFA)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Color accentPink = Color(0xFFF0BEF0);
  static const Color accentLavender = Color(0xFFE6D9FA);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF8A6FF0), Color(0xFF6E50DC), Color(0xFFE9A8E9)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient softGradient = LinearGradient(
    colors: [Color(0xFFF3EEFF), Color(0xFFFBE9FB)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}