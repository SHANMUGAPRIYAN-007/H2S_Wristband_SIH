import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/status_colors.dart';
import '../../models/site_status.dart';
import '../../widgets/exposure_overview.dart';
import '../../widgets/operational_metric_card.dart';
import '../../widgets/scan_wristband_cta.dart';
import '../../widgets/site_status_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.onScanWristband});

  final VoidCallback? onScanWristband;

  static String _greeting(DateTime now) {
    final hour = now.hour;
    if (hour < 12) {
      return 'Good morning, Safety Officer';
    }
    if (hour < 17) {
      return 'Good afternoon, Safety Officer';
    }
    return 'Good evening, Safety Officer';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final horizontal = constraints.maxWidth < 360 ? 14.0 : 20.0;

            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(horizontal, 12, horizontal, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _DashboardHeader(theme: theme),
                  const SizedBox(height: 18),
                  Text(
                    _greeting(DateTime.now()),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Site monitoring overview',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const SiteStatusCard(
                    status: SiteStatus(
                      level: SiteStatusLevel.normal,
                      lastUpdatedLabel: '2 min ago',
                    ),
                  ),
                  const SizedBox(height: 12),
                  _MetricsGrid(
                    maxWidth: constraints.maxWidth - (horizontal * 2),
                  ),
                  const SizedBox(height: 12),
                  const ExposureOverview(
                    levels: [
                      ExposureLevel(
                        label: 'Normal',
                        percent: 84,
                        color: StatusColors.normal,
                      ),
                      ExposureLevel(
                        label: 'Elevated',
                        percent: 10,
                        color: StatusColors.elevated,
                      ),
                      ExposureLevel(
                        label: 'High',
                        percent: 4,
                        color: StatusColors.high,
                      ),
                      ExposureLevel(
                        label: 'Critical',
                        percent: 2,
                        color: StatusColors.critical,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ScanWristbandCta(onPressed: onScanWristband ?? () {}),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({required this.theme});

  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppConstants.appName,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Industrial Safety',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Notifications',
          onPressed: () {},
          icon: const Icon(Icons.notifications_outlined),
        ),
      ],
    );
  }
}

class _MetricsGrid extends StatelessWidget {
  const _MetricsGrid({required this.maxWidth});

  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    const gap = 10.0;
    final cardWidth = (maxWidth - gap) / 2;

    return Wrap(
      spacing: gap,
      runSpacing: gap,
      children: [
        SizedBox(
          width: cardWidth,
          child: const OperationalMetricCard(value: '128', label: 'Workers'),
        ),
        SizedBox(
          width: cardWidth,
          child: const OperationalMetricCard(
            value: '121',
            label: 'Active Patches',
          ),
        ),
        SizedBox(
          width: cardWidth,
          child: const OperationalMetricCard(
            value: '09',
            label: 'Elevated',
            valueColor: StatusColors.elevated,
          ),
        ),
        SizedBox(
          width: cardWidth,
          child: const OperationalMetricCard(
            value: '03',
            label: 'High Risk',
            valueColor: StatusColors.high,
          ),
        ),
      ],
    );
  }
}
