import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/providers.dart';
import '../../../core/services/api_client.dart';
import '../../search/screens/price_result_screen.dart';

/// Photo-first entry point. The user takes or picks a photo, the Worker
/// identifies the product, and verified prices are shown on the result screen.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final ImagePicker _picker = ImagePicker();

  bool _busy = false;
  String _status = '';

  Future<void> _capture(ImageSource source) async {
    if (_busy) return;

    try {
      final image = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (image == null) return;
      await _analyze(image.path);
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> _analyze(String imagePath) async {
    setState(() {
      _busy = true;
      _status = 'Identifying the product...';
    });

    try {
      final product = await ref
          .read(geminiServiceProvider)
          .identifyProduct(imagePath: imagePath);

      final brand = (product['brand'] ?? '').toString().trim();
      final productName = (product['product_name'] ?? product['productName'] ?? '')
          .toString()
          .trim();
      final model = (product['model'] ?? '').toString().trim();
      final capacity = (product['capacity'] ?? '').toString().trim();

      if (brand.isEmpty && productName.isEmpty) {
        throw const ApiException(
          'The photo did not contain a recognisable product. Try a clearer shot.',
        );
      }

      if (mounted) setState(() => _status = 'Searching verified shop prices...');

      final search = ref.read(priceSearchServiceProvider);
      final rawResults = await search.searchProduct(
        brand: brand,
        productName: productName,
        model: model,
        capacity: capacity,
      );

      final verified = ref
          .read(priceComparisonServiceProvider)
          .verifyAndSort(
            results: rawResults,
            brand: brand,
            productName: productName,
            model: model,
            capacity: capacity,
          );

      if (!mounted) return;
      setState(() {
        _busy = false;
        _status = '';
      });

      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PriceResultScreen(
            brand: brand,
            productName: productName,
            model: model,
            capacity: capacity,
            results: verified,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _status = '';
      });
      _showError(error);
    }
  }

  void _showError(Object error) {
    if (!mounted) return;
    final message = error is ApiException
        ? error.message
        : 'Something went wrong. Please try again.';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('PriceEye')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    Icons.camera_alt_outlined,
                    size: 72,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Snap it. Know the price.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Take a photo of a product and PriceEye will identify it, '
                    'then compare verified shop prices in MMK and USD.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 28),
                  if (_busy) ...[
                    const Center(child: CircularProgressIndicator()),
                    const SizedBox(height: 12),
                    Text(
                      _status,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ] else ...[
                    FilledButton.icon(
                      onPressed: () => _capture(ImageSource.camera),
                      icon: const Icon(Icons.photo_camera),
                      label: const Text('Take a photo'),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () => _capture(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Choose from gallery'),
                    ),
                  ],
                  const SizedBox(height: 28),
                  Text(
                    'Prices are checked against live public listings. '
                    'Always confirm the final price with the shop.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
