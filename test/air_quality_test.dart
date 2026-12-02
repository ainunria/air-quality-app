import 'package:air_quality_app/models/air_quality.dart';
import 'package:air_quality_app/models/air_quality_exception.dart';
import 'package:air_quality_app/utils/aqi_helper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AirQuality.fromJson', () {
    test('mem-parsing data WAQI dengan benar', () {
      final data = {
        'aqi': 57,
        'city': {
          'name': 'Makassar',
          'geo': [-5.14, 119.41],
        },
        'dominentpol': 'pm25',
        'iaqi': {
          'pm25': {'v': 57},
          'pm10': {'v': 20.5},
          't': {'v': 29},
          'h': {'v': 80},
        },
        'time': {'s': '2026-12-01 08:00:00', 'tz': '+08:00'},
      };

      final result = AirQuality.fromJson(data);

      expect(result.aqi, 57);
      expect(result.cityName, 'Makassar');
      expect(result.dominantPollutant, 'pm25');
      expect(result.pollutants['pm10'], 20.5);
      expect(result.temperature, 29);
      expect(result.humidity, 80);
      expect(result.windSpeed, isNull);
      expect(result.updatedAt, '2026-12-01 08:00:00 (UTC+08:00)');
    });

    test('melempar exception jika AQI berupa "-"', () {
      expect(
        () => AirQuality.fromJson({'aqi': '-', 'city': {'name': 'X'}}),
        throwsA(isA<AirQualityException>()),
      );
    });
  });

  group('AqiHelper.categoryFor', () {
    test('menentukan kategori sesuai rentang AQI', () {
      expect(AqiHelper.categoryFor(30).label, 'Baik');
      expect(AqiHelper.categoryFor(75).label, 'Sedang');
      expect(AqiHelper.categoryFor(120).label, 'Tidak Sehat bagi Kelompok Sensitif');
      expect(AqiHelper.categoryFor(180).label, 'Tidak Sehat');
      expect(AqiHelper.categoryFor(250).label, 'Sangat Tidak Sehat');
      expect(AqiHelper.categoryFor(400).label, 'Berbahaya');
    });
  });
}
