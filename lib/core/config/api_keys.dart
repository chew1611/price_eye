import 'dart:io';

/// Build-time API keys supplied via `--dart-define`.
///
/// Example:
///   `flutter run --dart-define=GROQ_API_KEY=your_key_here --dart-define=TAVILY_API_KEY=your_key_here`
///
/// When no build-time values are supplied, the [fallback] constants are used
/// so `flutter run` works out of the box (you still need to replace them with
/// real keys before production use).
class ApiKeys {
  const ApiKeys._();

  /// Groq API key (for Llama 4 Scout vision).
  static String get groqKey {
    final defined = String.fromEnvironment('GROQ_API_KEY');
    if (defined.isNotEmpty) return defined;
    return _fallbackGroqKey;
  }

  /// Tavily API key (for search).
  static String get tavilyKey {
    final defined = String.fromEnvironment('TAVILY_API_KEY');
    if (defined.isNotEmpty) return defined;
    return _fallbackTavilyKey;
  }

  // ── fallback constants ──────────────────────────────────────────────
  // Replace these with your real keys before running or building.
  static const String _fallbackGroqKey = 'gsk_lWlTGxRIDTjDiN6GSmd0WGmd0WGdyb3FYuNtNP4RVRiMdfIcXrF3qWfiH';
  static const String _fallbackTavilyKey = 'your_tavily_api_key_here';
}