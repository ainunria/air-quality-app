import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/air_quality.dart';
import '../models/air_quality_exception.dart';

/// Penanda khusus: stasiun dengan nama itu tidak ada di WAQI.
class _StationNotFound extends AirQualityException {
  const _StationNotFound(super.message);
}

class AirQualityService {
  final http.Client _client;

  AirQualityService({http.Client? client}) : _client = client ?? http.Client();

  Future<AirQuality> fetchByCity(String city) async {
    final query = city.trim().replaceAll('/', ' ');
    if (query.isEmpty) {
      throw const AirQualityException('Nama kota tidak boleh kosong.');
    }

    try {
      return await _fetchFeed(query, label: query);
    } on _StationNotFound {
      // Nama tidak cocok persis -> cari stasiun lewat pencarian WAQI.
      final uid = await _searchStationUid(query);
      if (uid == null) rethrow;
      return _fetchFeed('@$uid', label: query);
    }
  }

  Future<AirQuality> _fetchFeed(String station, {required String label}) async {
    final url = Uri.https(
      ApiConfig.host,
      '/feed/$station/',
      {'token': ApiConfig.token},
    );

    final body = await _getJson(url);

    if (body['status'] != 'ok') {
      throw _errorFor(body['data'], label);
    }

    final data = body['data'];
    if (data is! Map<String, dynamic>) {
      throw AirQualityException('Data untuk "$label" tidak ditemukan.');
    }

    return AirQuality.fromJson(data);
  }

  Future<int?> _searchStationUid(String keyword) async {
    try {
      final url = Uri.https(
        ApiConfig.host,
        '/search/',
        {'token': ApiConfig.token, 'keyword': keyword},
      );
      final body = await _getJson(url);
      if (body['status'] != 'ok') return null;

      final data = body['data'];
      if (data is! List) return null;

      for (final item in data) {
        if (item is! Map) continue;
        final aqi = int.tryParse('${item['aqi']}'); // "-" -> null
        final uid = item['uid'];
        if (aqi != null && uid is int) return uid;
      }
    } on AirQualityException {
      return null;
    }
    return null;
  }

  /// Kirim GET lalu ubah respons menjadi Map. Semua error jaringan
  /// diubah menjadi AirQualityException dengan pesan yang ramah.
  Future<Map<String, dynamic>> _getJson(Uri url) async {
    final http.Response response;
    try {
      response = await _client.get(url).timeout(ApiConfig.timeout);
    } on TimeoutException {
      throw const AirQualityException(
        'Koneksi terlalu lama. Periksa internet kamu lalu coba lagi.',
      );
    } catch (_) {
      throw const AirQualityException(
        'Tidak dapat terhubung ke server. Periksa koneksi internet kamu.',
      );
    }

    if (response.statusCode != 200) {
      throw AirQualityException(
        'Server bermasalah (kode ${response.statusCode}). Coba lagi nanti.',
      );
    }

    final dynamic body;
    try {
      body = jsonDecode(response.body);
    } on FormatException {
      throw const AirQualityException('Format respons server tidak valid.');
    }

    if (body is! Map<String, dynamic>) {
      throw const AirQualityException('Format respons server tidak valid.');
    }
    return body;
  }

  AirQualityException _errorFor(dynamic data, String city) {
    final text = data is Map ? (data['message'] ?? '').toString() : '$data';
    final lower = text.toLowerCase();

    if (lower.contains('unknown station')) {
      return _StationNotFound(
        'Kota "$city" tidak ditemukan. Coba nama kota lain (mis. Jakarta, Bandung, London).',
      );
    }
    if (lower.contains('invalid key') || lower.contains('over quota')) {
      return const AirQualityException(
        'Token API tidak valid atau kuota habis. '
        'Isi token WAQI di lib/config/api_config.dart.',
      );
    }
    return AirQualityException(
      text.isEmpty ? 'Terjadi kesalahan saat mengambil data.' : text,
    );
  }

  void dispose() => _client.close();
}
