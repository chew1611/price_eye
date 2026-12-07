import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:testing/core/theme/app_theme.dart';
import 'package:testing/features/search/models/price_result.dart';

// Mock price data for testing - hardcoded/store prices
final List<PriceResult> _mockPriceResults = [
  PriceResult(
    title: 'Sony WH-1000XM5 Wireless Headphones',
    url: 'https://shop.com.mm/product/sony-wh1000xm5',
    description: 'Over-ear wireless headphones with noise cancellation',
    priceText: '1,850,000 MMK',
    amount: 1850000.0,
    currency: 'MMK',
    modelMatched: true,
    retrievedAt: DateTime.now().subtract(const Duration(minutes: 5)),
    shopName: 'Shop.com.mm',
  ),
  PriceResult(
    title: 'Sony WH-1000XM5 Wireless Headphones',
    url: 'https://ict.com.mm/sony-wh1000xm5',
    description: 'Genuine Sony headphones with warranty',
    priceText: '1,920,000 MMK',
    amount: 1920000.0,
    currency: 'MMK',
    modelMatched: true,
    retrievedAt: DateTime.now().subtract(const Duration(minutes: 12)),
    shopName: 'ICT.com.mm',
  ),
  PriceResult(
    title: 'Sony WH-1000XM5 Wireless Headphones',
    url: 'https://www.amazon.com/sony-wh1000xm5',
    description: 'Imported Sony headphones',
    priceText: '899.00 USD',
    amount: 899.0,
    currency: 'USD',
    modelMatched: true,
    retrievedAt: DateTime.now().subtract(const Duration(minutes: 20)),
    shopName: 'Amazon',
  ),
];

/// Result Screen - MVP Layout
/// Header: Back button and "Price Comparison" title.
/// Top Product Summary Glass Card: Shows product thumbnail, Detected Product Name, Brand, and Model.
/// Store Price List (sorted lowest to highest) styled as clean floating glass cards.
/// Bottom floating button: "Scan Another Product" with iridescent gradient fill.
class ResultScreen extends ConsumerWidget {
  const ResultScreen({
    super.key,
    required this.brand,
    required this.productName,
    required this.model,
    required this.imagePath,
  });

  final String brand;
  final String productName;
  final String model;
  final String imagePath;

  // Simulate price comparison data - sorted lowest to highest
  List<PriceResult> get _sortedPrices =>
      List.from(_mockPriceResults)
        ..sort((a, b) => a.amount!.compareTo(b.amount!));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(
            24,
          ).copyWith(bottom: MediaQuery.of(context).viewInsets.bottom + 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Product Summary Glass Card
                _ProductSummaryCard(
                  brand: brand,
                  productName: productName,
                  model: model,
                  imagePath: imagePath,
                ),
                const SizedBox(height: 24),
                // Store Price List header
                const _StorePriceListHeader(),
                const SizedBox(height: 16),
                _buildPriceList(context),
                const SizedBox(height: 32),
                // Bottom floating button: "Scan Another Product"
                _BottomScanButton(
                  onScanAnother: () {
                    Navigator.pop(context); // Go back to home screen
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        onPressed: () {
          Navigator.pop(context);
        },
      ),
      title: const Text(
        'Price Comparison',
        style: TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.textDarkSlate,
        ),
      ),
      backgroundColor: Colors.transparent,
      foregroundColor: AppColors.textDarkSlate,
      elevation: 0,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(
          color: AppColors.iridescentCyan.withValues(alpha: 0.2),
          height: 1,
        ),
      ),
    );
  }

  Widget _buildPriceList(BuildContext context) {
    if (_sortedPrices.isEmpty) {
      return Center(
        child: Text(
          'No price listings available',
          style: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 14,
            color: AppColors.textMutedGray,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // #1 Lowest Price Card - highlighted with glowing iridescent border
        _LowestPriceCard(result: _sortedPrices.first),
        const SizedBox(height: 16),
        // Other store price cards
        ..._sortedPrices
            .skip(1)
            .map((result) => _OtherPriceCard(result: result)),
      ],
    );
  }
}

/// Product Summary Glass Card - shows product thumbnail, name, brand, model
class _ProductSummaryCard extends StatelessWidget {
  final String brand;
  final String productName;
  final String model;
  final String imagePath;

  const _ProductSummaryCard({
    required this.brand,
    required this.productName,
    required this.model,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.glassSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border(
          // Glowing iridescent accent
          bottom: BorderSide(color: AppColors.iridescentCyan, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.iridescentCyan.withValues(alpha: 0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product thumbnail
          Container(
            height: 100,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: AppColors.backgroundBottom,
            ),
            child: const Icon(
              Icons.image_outlined,
              size: 48,
              color: AppColors.textMutedGray,
            ),
          ),
          const SizedBox(height: 16),
          // Detected product name and brand
          Text(
            productName,
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textDarkSlate,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 4),
          // Brand and model
          Row(
            children: [
              Text(
                'Brand: $brand',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 13,
                  color: AppColors.textMutedGray,
                ),
              ),
              const Spacer(),
              Text(
                'Model: $model',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 13,
                  color: AppColors.textMutedGray,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Last checked timestamp
          Text(
            'Last checked: 5 mins ago',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 11,
              color: AppColors.textMutedGray,
            ),
          ),
        ],
      ),
    );
  }
}

/// "#1 Lowest Price Card" with glowing iridescent border and "Cheapest" pill badge
class _LowestPriceCard extends StatelessWidget {
  final PriceResult result;

  const _LowestPriceCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final isMmk = result.currency == 'MMK';
    final usdEquivalent = (result.amount! * 0.05).toStringAsFixed(2);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.glassSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border(
          // Glowing iridescent border bottom
          bottom: BorderSide(color: AppColors.cheapestCardBorder, width: 2),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.iridescentCyan.withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cheapest pill badge
          Align(
            alignment: Alignment.topRight,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.cheapestBadge,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Cheapest',
                style: TextStyle(
                  color: AppColors.textDarkSlate,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'PlusJakartaSans',
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Product thumbnail
          Container(
            height: 80,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: AppColors.backgroundBottom,
            ),
            child: const Icon(
              Icons.image_outlined,
              size: 36,
              color: AppColors.textMutedGray,
            ),
          ),
          const SizedBox(height: 12),
          // Detected product name
          Text(
            result.title,
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textDarkSlate,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 4),
          // Brand and model
          Row(
            children: [
              Text(
                '${result.shopName} • ',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 12,
                  color: AppColors.textMutedGray,
                ),
              ),
              Text(
                'Model: ${result.model.isNotEmpty ? result.model : 'Standard'}',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 12,
                  color: AppColors.textMutedGray,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Price details
          Row(
            children: [
              // MMK price (bold) or USD
              Text(
                isMmk ? '${result.amount!.round()} MMK' : '\$$usdEquivalent',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDarkSlate,
                ),
              ),
              const Spacer(),
              // "View Deal" pill button
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.iridescentCyan,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'View Deal',
                  style: TextStyle(
                    color: AppColors.textDarkSlate,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'PlusJakartaSans',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          // Last checked timestamp
          Text(
            'Last checked: 5 mins ago',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 10,
              color: AppColors.textMutedGray,
            ),
          ),
        ],
      ),
    );
  }
}

/// Other store price cards (not the lowest)
class _OtherPriceCard extends StatelessWidget {
  final PriceResult result;

  const _OtherPriceCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final isMmk = result.currency == 'MMK';
    final usdEquivalent = (result.amount! * 0.05).toStringAsFixed(2);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.glassSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.textMutedGray.withValues(alpha: 0.2),
          width: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Shop name
          Expanded(
            child: Text(
              result.shopName,
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textDarkSlate,
              ),
            ),
          ),
          // Price
          Text(
            isMmk ? '${result.amount!.round()} MMK' : '\$$usdEquivalent',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textDarkSlate,
            ),
          ),
          // USD under (smaller)
          if (!isMmk)
            Text(
              '≈ \$$usdEquivalent',
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 10,
                color: AppColors.textMutedGray,
              ),
            ),
          const SizedBox(width: 8),
          // Last checked
          Text(
            '5m ago',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 10,
              color: AppColors.textMutedGray,
            ),
          ),
        ],
      ),
    );
  }
}

/// Header for the price list
class _StorePriceListHeader extends StatelessWidget {
  const _StorePriceListHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // "Store Price List" text
        const Text(
          'Store Price List',
          style: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textDarkSlate,
          ),
        ),
        const Spacer(),
        // Filter button (sort by, etc.)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.iridescentCyan.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.iridescentCyan.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: const Text(
            'Filter',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 10,
              color: AppColors.iridescentCyan,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

/// Bottom floating button: "Scan Another Product"
class _BottomScanButton extends StatelessWidget {
  final VoidCallback onScanAnother;

  const _BottomScanButton({required this.onScanAnother});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.bottomBarSurface,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AppColors.iridescentCyan.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Scan Another',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textDarkSlate,
            ),
          ),
          const SizedBox(width: 8),
          // Iridescent gradient accent
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              gradient: AppColors.heroGradient,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.iridescentCyan.withValues(alpha: 0.4),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.search,
              size: 18,
              color: AppColors.textDarkSlate,
            ),
          ),
        ],
      ),
    );
  }
}
