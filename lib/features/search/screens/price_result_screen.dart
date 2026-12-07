import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Shows the identified product and basic information.
/// Works without any API keys - displays uploaded image info.
class PriceResultScreen extends ConsumerWidget {
  const PriceResultScreen({
    super.key,
    required this.brand,
    required this.productName,
    this.model = '',
    this.capacity = '',
    this.imagePath,
    this.aiIdentified = false,
  });

  final String brand;
  final String productName;
  final String model;
  final String capacity;
  final String? imagePath;
  final bool? aiIdentified;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('PriceEye')),
      body: imagePath != null
          ? Image.file(
              File(imagePath!),
              width: 200,
              height: 200,
              fit: BoxFit.contain,
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}