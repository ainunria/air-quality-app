/// Error khusus aplikasi dengan pesan yang ramah dibaca pengguna.
class AirQualityException implements Exception {
  final String message;

  const AirQualityException(this.message);

  @override
  String toString() => message;
}
