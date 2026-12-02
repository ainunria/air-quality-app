import 'air_quality_exception.dart';

/// 1. MODEL (struktur data) + 2. FACTORY METHOD (fromJson)
///
/// Contoh respons WAQI (bagian "data"):
/// {
///   "aqi": 57,
///   "city": {"name": "Makassar", "geo": [-5.14, 119.41]},
///   "dominentpol": "pm25",
///   "iaqi": {"pm25": {"v": 57}, "pm10": {"v": 20}, "t": {"v": 29}, ...},
///   "time": {"s": "2026-12-01 08:00:00", "tz": "+08:00"}
/// }
class AirQuality {
  /// Kunci polutan yang ditampilkan.
  static const List<String> pollutantKeys = [
    'pm25',
    'pm10',
    'o3',
    'no2',
    'so2',
    'co',
  ];

  final int aqi;
  final String cityName;
  final String dominantPollutant;
  final Map<String, double> pollutants;
  final String updatedAt;
  final double? temperature;
  final double? humidity;
  final double? windSpeed;
  final double? pressure;
  final double? latitude;
  final double? longitude;

  const AirQuality({
    required this.aqi,
    required this.cityName,
    required this.dominantPollutant,
    required this.pollutants,
    required this.updatedAt,
    this.temperature,
    this.humidity,
    this.windSpeed,
    this.pressure,
    this.latitude,
    this.longitude,
  });

  /// [json] adalah isi field "data" dari respons WAQI.
  factory AirQuality.fromJson(Map<String, dynamic> json) {
    final aqiValue = _toDouble(json['aqi']);
    if (aqiValue == null) {
      // WAQI mengirim "-" jika stasiun belum punya data AQI.
      throw const AirQualityException(
        'Stasiun ini belum memiliki data AQI. Coba kota lain.',
      );
    }

    final iaqiRaw = json['iaqi'];
    final iaqi = iaqiRaw is Map ? iaqiRaw : const {};

    double? read(String key) {
      final item = iaqi[key];
      return item is Map ? _toDouble(item['v']) : null;
    }

    final pollutants = <String, double>{};
    for (final key in pollutantKeys) {
      final value = read(key);
      if (value != null) pollutants[key] = value;
    }

    final cityRaw = json['city'];
    final city = cityRaw is Map ? cityRaw : const {};
    final geo = city['geo'];
    double? lat;
    double? lon;
    if (geo is List && geo.length >= 2) {
      lat = _toDouble(geo[0]);
      lon = _toDouble(geo[1]);
    }

    final timeRaw = json['time'];
    final time = timeRaw is Map ? timeRaw : const {};
    final timeText = (time['s'] ?? '').toString();
    final tz = (time['tz'] ?? '').toString();

    return AirQuality(
      aqi: aqiValue.round(),
      cityName: (city['name'] ?? 'Tidak diketahui').toString(),
      dominantPollutant: (json['dominentpol'] ?? '').toString(),
      pollutants: pollutants,
      updatedAt: tz.isEmpty ? timeText : '$timeText (UTC$tz)',
      temperature: read('t'),
      humidity: read('h'),
      windSpeed: read('w'),
      pressure: read('p'),
      latitude: lat,
      longitude: lon,
    );
  }

  static double? _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }
}
