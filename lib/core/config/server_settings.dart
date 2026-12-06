import 'package:shared_preferences/shared_preferences.dart';

import 'app_config.dart';

/// Persists the Worker base URL.
///
/// This lets a physical phone (or a web build) point at a deployed Worker or a
/// LAN development server without rebuilding the app.
class ServerSettings {
  const ServerSettings._();

  static const String _key = 'priceeye_api_base_url';

  static Future<String> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key)?.trim();
    if (saved == null || saved.isEmpty) return AppConfig.defaultApiBaseUrl;
    return saved;
  }

  static Future<void> save(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, normalize(value));
  }

  static Future<void> reset() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  /// Trims whitespace and trailing slashes so request paths never get `//`.
  static String normalize(String value) {
    var result = value.trim();
    while (result.endsWith('/')) {
      result = result.substring(0, result.length - 1);
    }
    return result;
  }

  /// Returns an error message, or null when [value] is a usable http(s) URL.
  static String? validate(String value) {
    final normalized = normalize(value);
    if (normalized.isEmpty) return 'Enter the PriceEye server URL.';
    final uri = Uri.tryParse(normalized);
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      return 'Use a full URL such as https://priceeye-api.example.workers.dev';
    }
    return null;
  }
}
