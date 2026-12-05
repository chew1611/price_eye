/// Build-time configuration for the PriceEye client.
///
/// The Worker URL is supplied with:
/// `flutter build apk --dart-define=PRICEEYE_API_BASE=https://...`.
/// The default points at the Android emulator's host alias so local
/// development works with `wrangler dev --local`.
class AppConfig {
  const AppConfig._();

  static const String apiBaseUrl = String.fromEnvironment(
    'PRICEEYE_API_BASE',
    defaultValue: 'http://10.0.2.2:8787',
  );
}
