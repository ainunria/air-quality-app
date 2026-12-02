import 'package:flutter/material.dart';

import '../models/air_quality.dart';
import '../utils/aqi_helper.dart';

/// Grid nilai polutan (PM2.5, PM10, O3, NO2, SO2, CO).
class PollutantGrid extends StatelessWidget {
  final AirQuality data;

  const PollutantGrid({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final entries = data.pollutants.entries.toList();
    if (entries.isEmpty) return const SizedBox.shrink();

    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Detail Polutan',
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: entries.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.15,
          ),
          itemBuilder: (context, index) {
            final item = entries[index];
            return Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      AqiHelper.pollutantName(item.key),
                      style: textTheme.labelMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.value.toStringAsFixed(
                        item.value == item.value.roundToDouble() ? 0 : 1,
                      ),
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
