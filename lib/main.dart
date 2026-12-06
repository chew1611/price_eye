import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'features/home/screens/home_screen.dart';

/// Serverless entry point for PriceEye.
/// No Worker URL or PRICEEYE_API_BASE is required - all APIs are called directly from Flutter.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    const ProviderScope(
      child: PriceEyeApp(),
    ),
  );
}

class PriceEyeApp extends StatelessWidget {
  const PriceEyeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PriceEye',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: AppColors.background,
        useMaterial3: true,
      ),
      home: HomeScreen(),
    );
  }
}