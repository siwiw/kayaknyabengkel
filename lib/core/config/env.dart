class Env {
  /// Diubah lewat: --dart-define=API_BASE_URL=https://...
  /// 10.0.2.2 = alamat localhost komputer dari emulator Android.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://kayaknyabengkel-production.up.railway.app/api/v1',
  );

  /// true = pakai data contoh (mock). false = pakai API Laravel.
  /// Diubah lewat: --dart-define=USE_MOCK=false
  static const bool useMock = bool.fromEnvironment(
    'USE_MOCK',
    defaultValue: false,
  );
}