import '../../../core/utils/price_parser.dart';

/// One shop listing returned by the PriceEye Worker.
class PriceResult {
  const PriceResult({
    required this.title,
    required this.url,
    required this.description,
    this.publishedDate,
    required this.priceText,
    required this.amount,
    required this.currency,
    required this.modelMatched,
    required this.retrievedAt,
    this.shopName = '',
    this.model = '',
  });

  final String title;
  final String url;
  final String description;
  final DateTime? publishedDate;
  /// The exact price text found in the source listing.
  final String priceText;
  final double? amount;
  final String currency;
  final bool modelMatched;
  final DateTime retrievedAt;
  final String shopName;
  /// The product model identifier (e.g., WH-1000XM5)
  final String model;

  bool get hasPrice => amount != null && amount! > 0 && currency.isNotEmpty;

  /// The shop name, falling back to the URL host when a listing has no brand.
  String get displayShop {
    final named = shopName.trim();
    if (named.isNotEmpty) return named;

    final host = Uri.tryParse(url)?.host ?? '';
    if (host.startsWith('www.')) return host.substring(4);
    return host;
  }

  PriceResult copyWith({
    String? title,
    String? url,
    String? description,
    DateTime? publishedDate,
    String? priceText,
    double? amount,
    String? currency,
    bool? modelMatched,
    DateTime? retrievedAt,
    String? shopName,
    String? model,
  }) {
    return PriceResult(
      title: title ?? this.title,
      url: url ?? this.url,
      description: description ?? this.description,
      publishedDate: publishedDate ?? this.publishedDate,
      priceText: priceText ?? this.priceText,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      modelMatched: modelMatched ?? this.modelMatched,
      retrievedAt: retrievedAt ?? this.retrievedAt,
      shopName: shopName ?? this.shopName,
      model: model ?? this.model,
    );
  }

  /// Convenience for sorting mixed currencies once a rate is available.
  double amountInMmk(double mmkPerUsd) {
    if (amount == null) return double.infinity;
    if (currency == PriceParser.usd) return amount! * mmkPerUsd;
    return amount!;
  }
}
