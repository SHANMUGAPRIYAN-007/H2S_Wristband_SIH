import 'package:flutter/material.dart';

import '../core/constants/status_colors.dart';
import '../models/site_status.dart';

class SiteStatusCard extends StatelessWidget {
  const SiteStatusCard({super.key, required this.status});

  final SiteStatus status;

  Color get _indicatorColor {
    switch (status.level) {
      case SiteStatusLevel.normal:
        return StatusColors.normal;
      case SiteStatusLevel.elevated:
        return StatusColors.elevated;
      case SiteStatusLevel.high:
        return StatusColors.high;
      case SiteStatusLevel.critical:
        return StatusColors.critical;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _indicatorColor;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'SITE STATUS',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                letterSpacing: 1.4,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.35),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  status.label,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: color,
                    height: 1.1,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Last updated ${status.lastUpdatedLabel}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
