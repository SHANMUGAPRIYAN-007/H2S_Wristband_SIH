enum SiteStatusLevel { normal, elevated, high, critical }

class SiteStatus {
  const SiteStatus({required this.level, required this.lastUpdatedLabel});

  final SiteStatusLevel level;
  final String lastUpdatedLabel;

  String get label {
    switch (level) {
      case SiteStatusLevel.normal:
        return 'NORMAL';
      case SiteStatusLevel.elevated:
        return 'ELEVATED';
      case SiteStatusLevel.high:
        return 'HIGH';
      case SiteStatusLevel.critical:
        return 'CRITICAL';
    }
  }
}
