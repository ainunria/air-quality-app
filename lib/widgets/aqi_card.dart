import 'package:flutter/material.dart';

import '../models/air_quality.dart';
import '../utils/aqi_helper.dart';

/// Kartu utama: nama kota, angka AQI, kategori, dan saran kesehatan.
class AqiCard extends StatelessWidget {
  final AirQuality data;

  const AqiCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final category = AqiHelper.categoryFor(data.aqi);
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(
              data.cityName,
              textAlign: TextAlign.center,
              style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            if (data.updatedAt.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'Diperbarui: ${data.updatedAt}',
                textAlign: TextAlign.center,
                style: textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 24),
            Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                color: category.color,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: category.color.withValues(alpha: 0.4),
                    blurRadius: 24,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${data.aqi}',
                    style: TextStyle(
                      fontSize: 56,
                      fontWeight: FontWeight.bold,
                      color: category.onColor,
                    ),
                  ),
                  Text(
                    'US AQI',
                    style: TextStyle(
                      fontSize: 14,
                      letterSpacing: 1.2,
                      color: category.onColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(category.icon, color: category.color),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    category.label,
                    textAlign: TextAlign.center,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              category.advice,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium,
            ),
            if (data.dominantPollutant.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Polutan dominan: ${AqiHelper.pollutantName(data.dominantPollutant)}',
                style: textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
