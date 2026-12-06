import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import 'package:testing/core/config/api_keys.dart';
import 'package:testing/core/providers.dart';
import 'package:testing/core/services/groq_service.dart';
import 'package:testing/core/services/tavily_direct_service.dart';
import 'package:testing/core/theme/app_theme.dart';
import 'package:testing/features/search/screens/price_result_screen.dart';

/// Photo-first entry point. The user takes or picks a photo, the Groq Vision
/// model identifies the product, and verified prices are shown on the result screen.
class HomeScreen extends ConsumerWidget {
  HomeScreen({super.key});

  final ImagePicker _picker = ImagePicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.softGradient),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _Header(),
                    const SizedBox(height: 24),
                    Center(
                      child: Container(
                        width: 96,
                        height: 96,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.primaryGradient,
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x336E50DC),
                              blurRadius: 24,
                              offset: Offset(0, 10),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.image_search_rounded,
                          size: 44,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Find a cheaper price',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF2B2250),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Upload a product photo (for example, a cooker from City Mart) '
                      'and PriceEye will find cheaper options from other shops, '
                      'showing prices in MMK and USD.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 28),
                    _GradientButton(
                      onPressed: () => _capture(ImageSource.gallery, context, ref),
                      icon: Icons.upload_file,
                      label: 'Upload image',
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () => _capture(ImageSource.camera, context, ref),
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: const Text('Take a photo'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: const BorderSide(color: AppColors.primary),
                        foregroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _HowItWorks(theme: Theme.of(context)),
                    const SizedBox(height: 16),
                    Text(
                      'Prices come from public listings. Confirm the final price with the shop.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _capture(ImageSource source, BuildContext captureContext, WidgetRef captureRef) async {
    try {
      final image = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (image == null) return;
      await _analyze(image, captureRef, captureContext);
    } catch (error) {
      _showError(error, captureContext);
    }
  }

  Future<void> _analyze(
    XFile image,
    WidgetRef analyzeRef,
    BuildContext analyzeContext,
  ) async {
    try {
      final bytes = await image.readAsBytes();
      if (bytes.isEmpty) {
        throw GroqApiException(
          'The selected image is empty. Please choose another photo.',
        );
      }
      final mimeType = image.mimeType ?? '';

      final product = await GroqService.identifyProduct(
        imageBytes: bytes,
        mimeType: mimeType,
      );

      final brand = (product['brand'] ?? '').toString().trim();
      final productName = (product['product_name'] ?? product['productName'] ?? '')
          .toString()
          .trim();
      final model = (product['model'] ?? '').toString().trim();
      final capacity = (product['capacity'] ?? '').toString().trim();

      if (brand.isEmpty && productName.isEmpty) {
        throw GroqApiException(
          'The photo did not contain a recognisable product. Try a clearer shot.',
        );
      }

      final search = analyzeRef.read(priceSearchServiceProvider);
      final rawResults = await search.searchProduct(
        brand: brand,
        productName: productName,
        model: model,
        capacity: capacity,
      );

      final verified = analyzeRef
          .read(priceComparisonServiceProvider)
          .verifyAndSort(
            results: rawResults,
            brand: brand,
            productName: productName,
            model: model,
            capacity: capacity,
          );

      await Navigator.of(analyzeContext).push(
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
    } on GroqApiException catch (error) {
      _showError(error, analyzeContext);
    } catch (error) {
      _showError(GroqApiException('Something went wrong.'), analyzeContext);
    }
  }

  void _showError(Object? error, BuildContext context) {
    final message =
        error is GroqApiException ? error.message : 'Something went wrong.';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: SnackBarAction(
            label: 'Retry',
            onPressed: () {},
          ),
        ),
      );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ShaderMask(
          shaderCallback: (bounds) =>
              AppColors.primaryGradient.createShader(bounds),
          child: const Icon(Icons.auto_awesome, color: Colors.white, size: 28),
        ),
        const SizedBox(width: 8),
        ShaderMask(
          shaderCallback: (bounds) =>
              AppColors.primaryGradient.createShader(bounds),
          child: Text(
            'PriceEye',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

class _GradientButton extends StatelessWidget {
  const _GradientButton({
    required this.onPressed,
    required this.icon,
    required this.label,
  });

  final VoidCallback onPressed;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x336E50DC),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
        style: FilledButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _HowItWorks extends StatelessWidget {
  const _HowItWorks({required this.theme});

  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'How it works',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            const _StepRow(number: '1', text: 'Upload a product image'),
            const SizedBox(height: 6),
            const _StepRow(number: '2', text: 'AI identifies the product'),
            const SizedBox(height: 6),
            const _StepRow(number: '3', text: 'Compare cheaper shop prices (MMK / USD)'),
          ],
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.number, required this.text});

  final String number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Text(
            number,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
      ],
    );
  }
}