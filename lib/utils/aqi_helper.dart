import 'package:flutter/material.dart';

/// Kategori kualitas udara berdasarkan skala US EPA AQI.
class AqiCategory {
  final String label;
  final String advice;
  final Color color;
  final Color onColor;
  final IconData icon;

  const AqiCategory({
    required this.label,
    required this.advice,
    required this.color,
    required this.onColor,
    required this.icon,
  });
}

class AqiHelper {
  AqiHelper._();

  /// Menentukan kategori dengan if / else if / else.
  static AqiCategory categoryFor(int aqi) {
    if (aqi <= 50) {
      return const AqiCategory(
        label: 'Baik',
        advice: 'Kualitas udara bagus. Aman untuk beraktivitas di luar ruangan.',
        color: Color(0xFF2E9E5B),
        onColor: Colors.white,
        icon: Icons.sentiment_very_satisfied,
      );
    } else if (aqi <= 100) {
      return const AqiCategory(
        label: 'Sedang',
        advice:
            'Dapat diterima. Orang yang sangat sensitif sebaiknya mengurangi aktivitas berat di luar.',
        color: Color(0xFFF2C94C),
        onColor: Colors.black87,
        icon: Icons.sentiment_satisfied,
      );
    } else if (aqi <= 150) {
      return const AqiCategory(
        label: 'Tidak Sehat bagi Kelompok Sensitif',
        advice:
            'Penderita asma, anak-anak, dan lansia sebaiknya membatasi aktivitas di luar ruangan.',
        color: Color(0xFFF2994A),
        onColor: Colors.black87,
        icon: Icons.sentiment_neutral,
      );
    } else if (aqi <= 200) {
      return const AqiCategory(
        label: 'Tidak Sehat',
        advice:
            'Semua orang mulai terdampak. Kurangi aktivitas luar ruangan dan pakai masker.',
        color: Color(0xFFE5484D),
        onColor: Colors.white,
        icon: Icons.sentiment_dissatisfied,
      );
    } else if (aqi <= 300) {
      return const AqiCategory(
        label: 'Sangat Tidak Sehat',
        advice:
            'Hindari aktivitas di luar ruangan. Gunakan masker N95 jika terpaksa keluar.',
        color: Color(0xFF8E44AD),
        onColor: Colors.white,
        icon: Icons.sentiment_very_dissatisfied,
      );
    } else {
      return const AqiCategory(
        label: 'Berbahaya',
        advice:
            'Kondisi darurat. Tetap di dalam ruangan dengan jendela tertutup.',
        color: Color(0xFF7B1E2B),
        onColor: Colors.white,
        icon: Icons.warning_amber_rounded,
      );
    }
  }

  /// Nama tampilan polutan.
  static String pollutantName(String key) {
    switch (key) {
      case 'pm25':
        return 'PM2.5';
      case 'pm10':
        return 'PM10';
      case 'o3':
        return 'Ozon (O₃)';
      case 'no2':
        return 'NO₂';
      case 'so2':
        return 'SO₂';
      case 'co':
        return 'CO';
      default:
        return key.toUpperCase();
    }
  }
}
