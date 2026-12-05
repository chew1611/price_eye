import '../../../core/utils/price_parser.dart';
import '../models/price_result.dart';

/// Removes listings that are not the identified product and puts the cheapest
/// verified price first.
///
/// This is intentionally conservative: a listing is rejected when its model
/// number is different, when the stated capacity conflicts, or when it is an
/// accessory/ad/comparison page.
class PriceComparisonService {
  List<PriceResult> verifyAndSort({
    required List<PriceResult> results,
    required String brand,
    required String productName,
    required String model,
    String capacity = '',
  }) {
    final verified = <PriceResult>[];
    final normalizedModel = model.trim();

    for (final result in results) {
      if (!result.hasPrice) continue;

      final title = result.title.toLowerCase();
      final searchable = '$title ${result.description.toLowerCase()}';
      if (searchable.trim().isEmpty) continue;

      if (!_containsText(searchable, brand)) continue;
      if (_isAccessory(title)) continue;
      if (_isAdvertisement(title, result.url)) continue;
      if (!PriceParser.capacityMatches(result.title, capacity)) continue;

      final bool modelMatched;
      if (normalizedModel.isNotEmpty) {
        if (_containsModel(result.title, normalizedModel)) {
          modelMatched = true;
        } else {
          // If the listing names a different model identifier, never fall back
          // to a loose product-name match.
          if (_containsModelIdentifier(result.title)) continue;
          if (!_matchesProductName(result.title, productName)) continue;
          modelMatched = false;
        }
      } else {
        if (!_matchesProductName(result.title, productName)) continue;
        modelMatched = false;
      }

      verified.add(result.copyWith(modelMatched: modelMatched));
    }

    final deduped = _dedupe(verified);
    deduped.sort((a, b) {
      final byPrice = a.amount!.compareTo(b.amount!);
      if (byPrice != 0) return byPrice;
      if (a.modelMatched != b.modelMatched) {
        return a.modelMatched ? -1 : 1;
      }
      return a.title.compareTo(b.title);
    });
    return deduped;
  }

  bool _containsText(String text, String value) {
    final needle = value.trim().toLowerCase();
    if (needle.isEmpty) return true;
    final pattern = RegExp(
      r'(?<![a-z0-9])' + RegExp.escape(needle) + r'(?![a-z0-9])',
    );
    return pattern.hasMatch(text);
  }

  bool _containsModel(String text, String model) {
    final pattern = RegExp(
      r'(?<![a-z0-9])' +
          RegExp.escape(model.trim().toLowerCase()) +
          r'(?![a-z0-9])',
    );
    return pattern.hasMatch(text.toLowerCase());
  }

  bool _containsModelIdentifier(String text) {
    final pattern = RegExp(
      r'(?<![a-z0-9])(?:[a-z]{1,5}-[a-z0-9]*\d[a-z0-9]*|[a-z]{1,3}\d{3,}[a-z0-9]*)(?![a-z0-9])',
    );
    return pattern.hasMatch(text.toLowerCase());
  }

  bool _matchesProductName(String title, String productName) {
    final tokens = _significantTokens(productName);
    if (tokens.isEmpty) return true;
    final lowerTitle = title.toLowerCase();
    return tokens.every((token) => _containsToken(lowerTitle, token));
  }

  List<String> _significantTokens(String value) {
    const ignored = {
      'the',
      'and',
      'for',
      'with',
      'new',
      'used',
      'phone',
      'smartphone',
      'mobile',
      'series',
      '4g',
      '5g',
      'lte',
    };

    return value
        .toLowerCase()
        .split(RegExp(r'[^a-z0-9]+'))
        .where((token) => token.length > 1 && !ignored.contains(token))
        .toSet()
        .toList(growable: false);
  }

  bool _containsToken(String text, String token) {
    final pattern = RegExp(
      r'(?<![a-z0-9])' + RegExp.escape(token) + r'(?![a-z0-9])',
    );
    return pattern.hasMatch(text);
  }

  bool _isAccessory(String title) {
    if (RegExp(r'^\s*for\b').hasMatch(title)) return true;

    const accessoryWords = [
      'case',
      'cover',
      'protector',
      'screen protector',
      'tempered glass',
      'charger',
      'charging cable',
      'usb cable',
      'adapter',
      'pouch',
      'sleeve',
      'skin',
      'bumper',
      'holster',
      'mount',
      'holder',
      'strap',
      'wristband',
      'keyboard cover',
    ];

    return accessoryWords.any((word) => _containsToken(title, word));
  }

  bool _isAdvertisement(String title, String url) {
    if (RegExp(r'\b(?:sponsored|advertisement)\b').hasMatch(title)) {
      return true;
    }
    if (RegExp(r'\btop\s*\d+\b').hasMatch(title)) return true;
    if (RegExp(r'\b(?:vs|versus|comparison)\b').hasMatch(title)) return true;
    if (RegExp(r'\bbest\b.*\bdeals?\b').hasMatch(title)) return true;

    final uri = Uri.tryParse(url);
    final host = uri?.host.toLowerCase() ?? '';
    if (host.contains('googleadservices') ||
        host.contains('doubleclick') ||
        host.contains('googlesyndication')) {
      return true;
    }
    final path = uri?.path.toLowerCase() ?? '';
    return path.contains('/pagead') || path.contains('/aclk');
  }

  List<PriceResult> _dedupe(List<PriceResult> results) {
    final kept = <PriceResult>[];

    for (final result in results) {
      final urlKey = _urlKey(result.url);
      final titleKey = _titleKey(result);

      var index = -1;
      for (var i = 0; i < kept.length; i++) {
        if (_urlKey(kept[i].url) == urlKey ||
            _titleKey(kept[i]) == titleKey) {
          index = i;
          break;
        }
      }

      if (index == -1) {
        kept.add(result);
      } else {
        kept[index] = _prefer(kept[index], result);
      }
    }

    return kept;
  }

  PriceResult _prefer(PriceResult current, PriceResult candidate) {
    if (current.currency != candidate.currency) {
      // Never compare raw numbers across currencies. Prefer the MMK listing
      // when one is available, otherwise keep the first result.
      if (current.currency == PriceParser.mmk) return current;
      if (candidate.currency == PriceParser.mmk) return candidate;
      return current;
    }

    if (candidate.amount! < current.amount!) return candidate;
    return current;
  }

  String _urlKey(String rawUrl) {
    const trackingKeys = {
      'ref',
      'referrer',
      'fbclid',
      'gclid',
      'mc_cid',
      'mc_eid',
      'igshid',
      'srsltid',
    };

    final uri = Uri.tryParse(rawUrl);
    if (uri == null) return rawUrl.trim().toLowerCase();

    final params = <String, String>{};
    uri.queryParameters.forEach((key, value) {
      final lower = key.toLowerCase();
      if (lower.startsWith('utm_') || trackingKeys.contains(lower)) return;
      params[key] = value;
    });

    final sortedKeys = params.keys.toList()..sort();
    final sortedParams = <String, String>{
      for (final key in sortedKeys) key: params[key]!,
    };

    return Uri(
      scheme: uri.scheme.toLowerCase(),
      host: uri.host.toLowerCase(),
      path: uri.path,
      queryParameters: sortedParams.isEmpty ? null : sortedParams,
    ).toString();
  }

  String _titleKey(PriceResult result) {
    final host = Uri.tryParse(result.url)?.host.toLowerCase() ?? '';
    final title = result.title
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
        .trim();
    return '$host|$title';
  }
}
