import 'package:flutter/material.dart';

/// Riwayat pencarian (tersimpan di SharedPreferences).
class HistoryChips extends StatelessWidget {
  final List<String> history;
  final ValueChanged<String> onSelected;
  final VoidCallback onClear;

  const HistoryChips({
    super.key,
    required this.history,
    required this.onSelected,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) return const SizedBox.shrink();

    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Riwayat pencarian',
              style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            TextButton(onPressed: onClear, child: const Text('Hapus')),
          ],
        ),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final city in history)
              ActionChip(
                avatar: const Icon(Icons.history, size: 18),
                label: Text(city),
                onPressed: () => onSelected(city),
              ),
          ],
        ),
      ],
    );
  }
}
