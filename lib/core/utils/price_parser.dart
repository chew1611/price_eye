/// Extracts prices from free-form listing text.
///
/// Search results often contain specification numbers (128GB, 5G, 120Hz) and
/// promotional copy. A price is only accepted when it is attached to a known
/// currency marker, and amounts in discount/shipping/deposit contexts are
/// ignored unless the caller explicitly asks for them.
class PriceParser {
  const PriceParser._();

  static const String mmk = 'MMK';
  static const String usd = 'USD';

  // A number with optional thousands separators and decimals: 2,450,000 or
  // 45,999.50 or 120000.
  static const String _numberPattern =
      r'\d{1,3}(?:,\d{3})+(?:\.\d+)?|\d+(?:\.\d+)?';

  static final RegExp _mmkAfter = RegExp(
    '($_numberPattern)\\s*(?:MMK|Kyats?|Ks|K|ကျပ်)(?![A-Za-z])',
    caseSensitive: false,
  );

  static final RegExp _mmkBefore = RegExp(
    '(?<![A-Za-z])(?:MMK|Kyats?|Ks|K|ကျပ်)\\s*($_numberPattern)',
    caseSensitive: false,
  );

  static final RegExp _usdBefore = RegExp(
    '(?<![A-Za-z])(?:US\\\$|\\\$|USD)\\s*($_numberPattern)',
    caseSensitive: false,
  );

  static final RegExp _usdAfter = RegExp(
    '($_numberPattern)\\s*USD(?![A-Za-z])',
    caseSensitive: false,
  );

  static final RegExp _rejectedBefore = RegExp(
    r'\b(?:save|saving|discount|was|original|old|before|deposit|shipping|delivery|over|above|starting\s+at)\b',
    caseSensitive: false,
  );

  static final RegExp _rejectedAfter = RegExp(
    r'\b(?:off|deposit|shipping|delivery|monthly|was)\b|/\s*mo\b|\bper\s+month\b',
    caseSensitive: false,
  );

  static final RegExp _contextSeparator = RegExp(r'[,.;\n\r](?=\s|$)');

  static final RegExp _capacityPattern = RegExp(
    r'(\d+)\s*(gb|tb)',
    caseSensitive: false,
  );

  /// Reads the most relevant price in [text].
  ///
  /// MMK wins when both currencies are present, because the app's primary
  /// market is Myanmar. Returns null when no plausible price is found.
  static Price? parse(String text, {bool skipRejectedContexts = true}) {
    final prices = parseAll(text, skipRejectedContexts: skipRejectedContexts);
    if (prices.isEmpty) return null;
    for (final price in prices) {
      if (price.currency == mmk) return price;
    }
    return prices.first;
  }

  /// Reads every plausible price in [text], in the order they appear.
  static List<Price> parseAll(
    String text, {
    bool skipRejectedContexts = true,
  }) {
    if (text.trim().isEmpty) return const [];

    final candidates = <_RawPrice>[];

    void collect(RegExp expression, String currency) {
      for (final match in expression.allMatches(text)) {
        final amount = _parseAmount(match.group(1));
        if (amount == null) continue;
        candidates.add(
          _RawPrice(
            amount: amount,
            currency: currency,
            raw: match.group(0)!.trim(),
            start: match.start,
            end: match.end,
          ),
        );
      }
    }

    collect(_mmkAfter, mmk);
    collect(_mmkBefore, mmk);
    collect(_usdBefore, usd);
    collect(_usdAfter, usd);

    candidates.sort((a, b) {
      final byStart = a.start.compareTo(b.start);
      if (byStart != 0) return byStart;
      return b.end.compareTo(a.end);
    });

    final accepted = <Price>[];
    var lastEnd = -1;
    for (final candidate in candidates) {
      // Ignore overlapping matches produced by the alternative expressions.
      if (candidate.start < lastEnd) continue;
      lastEnd = candidate.end;

      if (!_isPlausible(candidate)) continue;
      if (skipRejectedContexts && _isRejectedContext(text, candidate)) {
        continue;
      }

      accepted.add(
        Price(
          amount: candidate.amount,
          currency: candidate.currency,
          raw: candidate.raw,
        ),
      );
    }

    return List.unmodifiable(accepted);
  }

  /// Whether [text] states a capacity that conflicts with [capacity].
  ///
  /// A listing that does not mention capacity is kept; only an explicitly
  /// different capacity (for example 256GB when 128GB was identified) is
  /// treated as a different product.
  static bool capacityMatches(String text, String capacity) {
    final requested = _normalizeCapacity(capacity);
    if (requested == null) return true;

    final stated = _capacityPattern
        .allMatches(text)
        .map((match) => '${match.group(1)}${match.group(2)!.toUpperCase()}')
        .toList(growable: false);

    if (stated.isEmpty) return true;
    return stated.contains(requested);
  }

  static String? _normalizeCapacity(String capacity) {
    final match = _capacityPattern.firstMatch(capacity);
    if (match == null) return null;
    return '${match.group(1)}${match.group(2)!.toUpperCase()}';
  }

  static double? _parseAmount(String? value) {
    if (value == null) return null;
    final amount = double.tryParse(value.replaceAll(',', ''));
    if (amount == null || !amount.isFinite || amount <= 0) return null;
    return amount;
  }

  static bool _isPlausible(_RawPrice price) {
    // A tiny kyat amount is normally a deposit or a teaser, not a product.
    if (price.currency == mmk) return price.amount >= 1000;
    if (price.currency == usd) return price.amount >= 1;
    return true;
  }

  static bool _isRejectedContext(String text, _RawPrice price) {
    final before = _beforeContext(text, price.start);
    final after = _afterContext(text, price.end);
    return _rejectedBefore.hasMatch(before) || _rejectedAfter.hasMatch(after);
  }

  static String _beforeContext(String text, int start) {
    final from = start > 48 ? start - 48 : 0;
    final chunk = text.substring(from, start).toLowerCase();
    var cut = -1;
    for (final match in _contextSeparator.allMatches(chunk)) {
      cut = match.start;
    }
    return cut == -1 ? chunk : chunk.substring(cut + 1);
  }

  static String _afterContext(String text, int end) {
    final to = end + 32 < text.length ? end + 32 : text.length;
    final chunk = text.substring(end, to).toLowerCase();
    final separator = _contextSeparator.firstMatch(chunk);
    return separator == null ? chunk : chunk.substring(0, separator.start);
  }
}

/// A parsed price and the exact text it was read from.
class Price {
  const Price({
    required this.amount,
    required this.currency,
    required this.raw,
  });

  final double amount;
  final String currency;
  final String raw;
}

class _RawPrice {
  const _RawPrice({
    required this.amount,
    required this.currency,
    required this.raw,
    required this.start,
    required this.end,
  });

  final double amount;
  final String currency;
  final String raw;
  final int start;
  final int end;
}
