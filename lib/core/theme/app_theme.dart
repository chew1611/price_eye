import 'package:flutter/material.dart';

/// Central app colors/gradients (inspired by the provided Dribbble design).
class AppColors {
  const AppColors._();

  // Primary purple
  static const Color primary = Color(0xFF6E50DC);
  static const Color primaryDark = Color(0xFF4A35B5);

  // Soft pink/lavender accent from the design
  static const Color accentPink = Color(0xFFF0BEF0);
  static const Color accentLavender = Color(0xFFE6D9FA);

  static const Color background = Color(0xFFF8F6FF);
  static const Color surface = Colors.white;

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
