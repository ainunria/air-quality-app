class ApiConfig {
  ApiConfig._();

  static const String host = 'api.waqi.info';

  static const String token = String.fromEnvironment(
    'WAQI_TOKEN',
    defaultValue: '47762c31c4bbda215f8d824dc2347df9c43420c2',
  );

  /// Kota yang dicari saat aplikasi pertama kali dibuka.
  static const String defaultCity = 'Jakarta';

  static const Duration timeout = Duration(seconds: 12);
}