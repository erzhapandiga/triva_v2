/// Build-time configuration, passed with `--dart-define`.
///
/// Example (Android emulator talking to the local backend):
/// ```
/// flutter run --dart-define=BACKEND_URL=http://10.0.2.2:3000
/// ```
/// When BACKEND_URL is empty the app runs in demo mode: Midtrans payment and
/// RajaOngkir shipping/tracking are simulated locally and labelled as such.
class AppConfig {
  AppConfig._();

  static const String backendUrl = String.fromEnvironment('BACKEND_URL');

  static bool get hasBackend => backendUrl.trim().isNotEmpty;

  static Uri endpoint(String path, [Map<String, String>? query]) {
    final base = backendUrl.endsWith('/')
        ? backendUrl.substring(0, backendUrl.length - 1)
        : backendUrl;
    return Uri.parse('$base$path').replace(queryParameters: query);
  }

  /// Approximate packed weight of one iPhone unit (box + bubble wrap), grams.
  static const int weightPerUnitGram = 500;

  /// Couriers queried from RajaOngkir, colon separated.
  static const String couriers = 'jne:sicepat:jnt:pos:anteraja';

  /// Couriers selectable on the tracking screen (code → label).
  static const Map<String, String> trackingCouriers = {
    'jne': 'JNE',
    'sicepat': 'SiCepat',
    'jnt': 'J&T Express',
    'pos': 'POS Indonesia',
    'anteraja': 'AnterAja',
    'tiki': 'TIKI',
    'ninja': 'Ninja Xpress',
    'ide': 'ID Express',
  };
}
