import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:testing/core/config/api_keys.dart';
import 'package:testing/core/services/exchange_rate_direct_service.dart';
import 'package:testing/core/theme/app_theme.dart';
import 'package:testing/core/utils/price_parser.dart';
import 'package:testing/core/providers.dart';
import 'package:testing/features/search/models/price_result.dart';

/// Shows the identified product and the verified shop listings.
///
/// When an exchange rate is available, listings are sorted by their effective
/// MMK price and each price is shown in both currencies. If the rate cannot be
/// fetched, the original listing currency is shown unchanged.
class PriceResultScreen extends ConsumerWidget {
  const PriceResultScreen({
    super.key,
    required this.brand,
    required this.productName,
    this.model = '',
    this.capacity = '',
    required this.results,
  });

  final String brand;
  final String productName;
  final String model;
  final String capacity;
  final List<PriceResult> results;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rateAsync = ref.watch(exchangeRateProvider);
    final rate = rateAsync.value;

    final sorted = [...results];
    if (rate != null) {
      sorted.sort(
        (a, b) => a
            .amountInMmk(rate.mmkPerUsd)
            .compareTo(b.amountInMmk(rate.mmkPerUsd)),
      );
    } else {
      sorted.sort((a, b) {
        if (a.currency == b.currency) return a.amount!.compareTo(b.amount!);
        if (a.currency == PriceParser.mmk) return -1;
        if (b.currency == PriceParser.mmk) return 1;
        return a.amount!.compareTo(b.amount!);
      });
    }

    return Scaffold(
      appBar: AppBar(title: const Text('PriceEye')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          _ProductHeader(
            brand: brand,
            productName: productName,
            model: model,
            capacity: capacity,
          ),
          const SizedBox(height: 16),
          if (sorted.isEmpty)
            const _EmptyResults()
          else ...[
            Text(
              'Cheaper options from shops',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'Prices shown in MMK and USD when exchange rate is available.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < sorted.length; i++) ...[
              _ResultCard(
                result: sorted[i],
                rate: rate,
                isBestPrice: i == 0,
              ),
              const SizedBox(height: 12),
            ],
          ],
          if (rate != null)
            _RateFooter(rate: rate)
          else if (rateAsync.hasError)
            const _RateUnavailable(),
        ],
      ),
    );
  }
}

class _ProductHeader extends StatelessWidget {
  const _ProductHeader({
    required this.brand,
    required this.productName,
    required this.model,
    required this.capacity,
  });

  final String brand;
  final String productName;
  final String model;
  final String capacity;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = [brand, productName]
        .where((part) => part.trim().isNotEmpty)
        .join(' ');

    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'AI identified product',
              style: theme.textTheme.labelLarge?.copyWith(
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              title.isEmpty ? 'Unidentified product' : title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            if (model.trim().isNotEmpty || capacity.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  if (model.trim().isNotEmpty)
                    Chip(
                      label: Text('Model ${model.trim()}'),
                      visualDensity: VisualDensity.compact,
                    ),
                  if (capacity.trim().isNotEmpty)
                    Chip(
                      label: Text(capacity.trim()),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.result,
    required this.rate,
    required this.isBestPrice,
  });

  final PriceResult result;
  final ExchangeRate? rate;
  final bool isBestPrice;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final converted = rate == null ? null : _convertedPrice(result, rate!);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    result.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (isBestPrice) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'BEST PRICE',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onPrimary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 4),
            Text(
              result.displayShop,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _originalPrice(result),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (converted != null) ...[
              const SizedBox(height: 2),
              Text(
                converted,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              'Last checked: ${_formatTimestamp(result.retrievedAt)}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => _openListing(context, result.url),
                icon: const Icon(Icons.open_in_new, size: 18),
                label: const Text('Visit shop'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _originalPrice(PriceResult result) {
    final amount = result.amount;
    if (amount == null) return result.priceText;

    if (result.currency == PriceParser.usd) {
      return '\$${_formatDecimal(amount, 2)}';
    }
    if (result.currency == PriceParser.mmk) {
      return '${_formatDecimal(amount, 0)} MMK';
    }
    return '${_formatDecimal(amount, 0)} ${result.currency}'.trim();
  }

  static String? _convertedPrice(PriceResult result, ExchangeRate rate) {
    final amount = result.amount;
    if (amount == null) return null;

    if (result.currency == PriceParser.usd) {
      return '${rate.usdToMmk(amount).toInt()} MMK';
    }
    if (result.currency == PriceParser.mmk) {
      return '\$${_formatDecimal(rate.mmkToUsd(amount), 2)}';
    }
    return null;
  }
}

class _RateFooter extends StatelessWidget {
  const _RateFooter({required this.rate});

  final ExchangeRate rate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Exchange rate: 1 USD = ${_formatDecimal(rate.mmkPerUsd, 0)} MMK',
            style: theme.textTheme.bodySmall,
          ),
          Text(
            'Source: ${rate.source}',
            style: theme.textTheme.bodySmall,
          ),
          Text(
            'Last updated: ${_formatTimestamp(rate.updatedAt)}',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _RateUnavailable extends StatelessWidget {
  const _RateUnavailable();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        'Exchange rate unavailable. Showing each listing in its original currency.',
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(
              Icons.search_off,
              size: 40,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 10),
            Text(
              'No verified shop prices found for this product.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'Try a clearer photo or a close-up of the model label.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _openListing(BuildContext context, String url) async {
  final messenger = ScaffoldMessenger.of(context);
  final uri = Uri.tryParse(url);
  var opened = false;
  if (uri != null) {
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
  }

  if (!opened) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Could not open the shop listing.')),
    );
  }
}

String _formatTimestamp(DateTime value) {
  final local = value.toLocal();
  final year = local.year.toString().padLeft(4, '0');
  final month = local.month.toString().padLeft(2, '0');
  final day = local.day.toString().padLeft(2, '0');
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return '$year-$month-$day $hour:$minute';
}

String _formatDecimal(double value, int fractionDigits) {
  final fixed = value.toStringAsFixed(fractionDigits);
  final parts = fixed.split('.');
  final grouped = _groupDigits(parts.first);
  return parts.length == 1 ? grouped : '$grouped.${parts[1]}';
}

String _groupDigits(String digits) {
  final negative = digits.startsWith('-');
  final value = negative ? digits.substring(1) : digits;
  final buffer = StringBuffer();
  for (var i = 0; i < value.length; i++) {
    if (i > 0 && (value.length - i) % 3 == 0) buffer.write(',');
    buffer.write(value[i]);
  }
  return negative ? '-$buffer' : buffer.toString();
}