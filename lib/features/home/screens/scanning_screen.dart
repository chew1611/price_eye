import 'dart:ui';
import 'package:flutter/material.dart';

import 'result_screen.dart';

/// Color constants for the Glassmorphism product scanner UI
class ScannerColors {
  // Pastel mesh gradient stops
  static const pastelLavender = Color(0xFFEEF2FF);
  static const softSkyBlue = Color(0xFFF0F9FF);
  static const pureWhite = Color(0xFFFFFFFF);

  // Frosted glass colors
  static const glassFill = Color(0xFFFFFFFF);
  static const glassBorder = Color(0xFFE2E8F0);
  static const glassFillOpacity5 = Color(0x7AFFFFFF);
  static const glassFillOpacity45 = Color(0x75FFFFFF);
  static const glassFillOpacity6 = Color(0x99FFFFFF);
  static const glassBorderOpacity7 = Color(0xB2FFFFFF);

  // Indigo colors
  static const indigoPrimary = Color(0xFF6366F1);
  static const indigoSecondary = Color(0xFF4F46E5);
  static const indigoAccent = Color(0xFF6366F1);

  // Dark slate colors
  static const darkSlate = Color(0xFF1E293B);
  static const mutedSlate = Color(0xFF64748B);

  // Soft blurred glows
  static const glowIndigo = Color(0x266366F1); // 15% opacity
  static const glowCyan = Color(0x2638BDF8); // 15% opacity
}

/// Glassmorphism product scanner screen
/// - Frosted glass cards with blurred backgrounds
/// - Pastel mesh gradient background
/// - Indigo-themed action hierarchy
/// - Glass pill search input
class ScanningScreen extends StatefulWidget {
  final String? imagePath;

  const ScanningScreen({super.key, this.imagePath});

  @override
  State<ScanningScreen> createState() => _ScanningScreenState();
}

class _ScanningScreenState extends State<ScanningScreen> {
  @override
  void initState() {
    super.initState();

    // Simulate status transitions automatically after 2 seconds,
    // then navigate to result screen
    // TODO: Consider user-triggered navigation instead of automatic.
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const ResultScreen(
            brand: 'Sony',
            productName: 'WH-1000XM5 Wireless Headphones',
            model: 'WH-1000XM5',
            imagePath: 'assets/sample_headphones.jpg',
          ),
        ),
      );
    });
  }

  // TODO: Add actual onTap handlers for photo/take actions
  void _onTakePhoto() {
    // TODO: Implement take photo action
  }

  void _onUploadImage() {
    // TODO: Implement upload image action
  }

  void _onSampleScan() {
    // TODO: Implement sample scan navigation
  }

  void _onSearchSubmitted(String query) {
    // TODO: Implement search submission
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // --- Background: soft pastel mesh-like gradient ---
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    ScannerColors.pastelLavender,
                    ScannerColors.softSkyBlue,
                    ScannerColors.pureWhite,
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),

            // --- Ambient glows (blurred circular soft colors) ---
            // Glow #6366F1 (indigo) 15% opacity
            Positioned(
              top: -40,
              left: -40,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ScannerColors.glowIndigo,
                ),
              ),
            ),
            // Glow #38BDF8 (cyan) 15% opacity
            Positioned(
              bottom: -50,
              right: -50,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ScannerColors.glowCyan,
                ),
              ),
            ),

            // Back button for navigation
            Positioned(
              left: 12,
              top: 12,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.5),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.8),
                      width: 1,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 20,
                    color: ScannerColors.indigoPrimary,
                  ),
                ),
              ),
            ),

            // --- Hero Section (Top) ---
            Positioned(
              top: 24,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  // Frosted glass circular badge with camera icon
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.5),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.8),
                            width: 1,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.camera_alt_rounded,
                          size: 44,
                          color: ScannerColors.indigoPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Headline text
                  Text(
                    'Scan any product,\nfind the best price instantly',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: ScannerColors.darkSlate,
                      height: 1.3,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            // --- Action Hierarchy (Middle) ---
            Positioned(
              top: 200,
              left: 24,
              right: 24,
              child: Row(
                children: [
                  // Left Card (Primary): Take Photo
                  Expanded(
                    child: _GlassActionCard(
                      primary: true,
                      title: 'Take Photo',
                      gradientStart: ScannerColors.indigoPrimary,
                      gradientEnd: ScannerColors.indigoSecondary,
                      icon: Icons.camera_alt_rounded,
                      textColor: Colors.white,
                      onTap: _onTakePhoto,
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Right Card (Secondary - Frosted Glass): Upload Image
                  Expanded(
                    child: _GlassActionCard(
                      primary: false,
                      title: 'Upload Image',
                      // No gradient; frosted glass background
                      backgroundColor: ScannerColors.glassFillOpacity45,
                      borderColor: Colors.white.withValues(alpha: 0.7),
                      icon: Icons.image_rounded,
                      textColor: ScannerColors.darkSlate,
                      onTap: _onUploadImage,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ],
              ),
            ),

            // Below the two cards: "Try a Sample Scan" TextButton
            Positioned(
              top: 340,
              left: 24,
              right: 24,
              child: TextButton.icon(
                onPressed: _onSampleScan,
                icon: Icon(
                  Icons.search_rounded,
                  color: ScannerColors.indigoPrimary,
                ),
                label: const Text(
                  'Try a Sample Scan',
                  style: TextStyle(
                    color: ScannerColors.indigoPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
            ),

            // --- Bottom Search Input (Glass Pill) ---
            Positioned(
              bottom: 24,
              left: 24,
              right: 24,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.5),
                    width: 1,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(30),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      width: double.infinity,
                      height: 56,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.6),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.5),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          // No left-side search icon (duplicate removed)
                          const SizedBox(width: 16),
                          // Hint text
                          Expanded(
                            child: TextField(
                              onSubmitted: _onSearchSubmitted,
                              decoration: const InputDecoration(
                                hintText: 'Or paste product name...',
                                hintStyle: TextStyle(
                                  color: Color(0xFF64748B),
                                  fontSize: 16,
                                  fontFamily: 'PlusJakartaSans',
                                ),
                                border: InputBorder.none,
                              ),
                              style: const TextStyle(
                                color: Colors.black87,
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 16,
                              ),
                            ),
                          ),
                          // Single circular Indigo search button
                          Container(
                            margin: const EdgeInsets.only(left: 8),
                            decoration: BoxDecoration(
                              color: ScannerColors.indigoPrimary,
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              icon: const Icon(
                                Icons.search_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                              onPressed: () {
                                // Trigger search with empty or default query
                                _onSearchSubmitted('');
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Reusable glass action card widget
class _GlassActionCard extends StatelessWidget {
  final bool primary;
  final String title;
  final Color gradientStart;
  final Color gradientEnd;
  final IconData icon;
  final Color textColor;
  final VoidCallback onTap;
  final Color? backgroundColor;
  final Color? borderColor;
  final BorderRadiusGeometry? borderRadius;

  const _GlassActionCard({
    required this.primary,
    required this.title,
    required this.icon,
    required this.textColor,
    required this.onTap,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius,
    this.gradientStart = Colors.transparent,
    this.gradientEnd = Colors.transparent,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: primary ? 12 : 10,
          sigmaY: primary ? 12 : 10,
        ),
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color:
                  backgroundColor ??
                  (primary
                      ? Colors.transparent
                      : Colors.white.withValues(alpha: 0.45)),
              gradient: primary
                  ? LinearGradient(
                      colors: [gradientStart, gradientEnd],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              border: Border.all(
                color: borderColor ?? Colors.white.withValues(alpha: 0.7),
                width: 1.5,
              ),
              boxShadow: primary
                  ? [
                      BoxShadow(
                        color: gradientStart.withValues(alpha: 0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 28, color: textColor),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    fontFamily: 'PlusJakartaSans',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
