import 'package:flutter/foundation.dart';

/// Build-time configuration for the PriceEye client.
///
/// The Worker URL can be supplied with:
/// `flutter build apk --dart-define=PRICEEYE_API_BASE=https://...`.
///
/// When no build-time value is supplied, local development defaults are used:
/// the Android emulator's host alias on mobile and `localhost` on the web.
/// On a physical phone the URL must be set from the app's server settings (or
/// baked in with `--dart-define`), because `10.0.2.2` only exists inside the
/// Android emulator.
class AppConfig {
  const AppConfig._();

  static const String _definedApiBaseUrl = String.fromEnvironment(
    'PRICEEYE_API_BASE',
  );

  static String get defaultApiBaseUrl {
    final defined = _definedApiBaseUrl.trim();
    if (defined.isNotEmpty) return defined;
    if (kIsWeb) return 'http://localhost:8787';
    return 'http://10.0.2.2:8787';
  }
 }
