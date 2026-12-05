import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/home/screens/home_screen.dart';

void main() {
  runApp(const ProviderScope(child: PriceEyeApp()));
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
          seedColor: const Color(0xFF0E7C66),
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
