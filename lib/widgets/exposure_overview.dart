import 'package:flutter/material.dart';

class ExposureLevel {
  const ExposureLevel({
    required this.label,
    required this.percent,
    required this.color,
  });

  final String label;
  final double percent;
  final Color color;
}

class ExposureOverview extends StatelessWidget {
  const ExposureOverview({super.key, required this.levels});

  final List<ExposureLevel> levels;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Exposure Overview',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 14),
            for (var i = 0; i < levels.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              _ExposureBar(level: levels[i]),
            ],
          ],
        ),
      ),
    );
  }
}

class _ExposureBar extends StatelessWidget {
  const _ExposureBar({required this.level});

  final ExposureLevel level;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fraction = (level.percent / 100).clamp(0.0, 1.0);

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                level.label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Text(
              '${level.percent.toStringAsFixed(0)}%',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: level.color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 7,
            color: level.color,
            backgroundColor: theme.colorScheme.outlineVariant,
          ),
        ),
      ],
    );
  }
}
