import 'package:flutter/material.dart';

import '../models/air_quality.dart';

/// Baris info cuaca: suhu, kelembapan, angin, tekanan.
class WeatherRow extends StatelessWidget {
  final AirQuality data;

  const WeatherRow({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[
      if (data.temperature != null)
        _InfoItem(
          icon: Icons.thermostat,
          value: '${data.temperature!.toStringAsFixed(0)}°C',
          label: 'Suhu',
        ),
      if (data.humidity != null)
        _InfoItem(
          icon: Icons.water_drop_outlined,
          value: '${data.humidity!.toStringAsFixed(0)}%',
          label: 'Lembap',
        ),
      if (data.windSpeed != null)
        _InfoItem(
          icon: Icons.air,
          value: '${data.windSpeed!.toStringAsFixed(1)} m/s',
          label: 'Angin',
        ),
      if (data.pressure != null)
        _InfoItem(
          icon: Icons.speed,
          value: '${data.pressure!.toStringAsFixed(0)} hPa',
          label: 'Tekanan',
        ),
    ];

    if (items.isEmpty) return const SizedBox.shrink();

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: items,
        ),
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _InfoItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 26),
        const SizedBox(height: 6),
        Text(
          value,
          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        Text(label, style: textTheme.bodySmall),
      ],
    );
  }
}
