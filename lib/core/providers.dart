import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

// Minimal provider for image picker state
final imagePickerProvider = StateProvider<(XFile?, String?)>((ref) => (null, ''));

// Product state provider
final productStateProvider = StateProvider<Map<String, String>>((ref) => {});

// API keys - minimal, only what's absolutely needed
final apiKeysProvider = Provider<Map<String, String>>((ref) {
  return {};
});