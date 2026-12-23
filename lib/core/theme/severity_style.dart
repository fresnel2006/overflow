import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../domain/severity.dart';
import 'app_colors.dart';

extension SeverityStyle on Severity {
  Color get color => switch (this) {
    Severity.normal => AppColors.success,
    Severity.vigilance => AppColors.warning,
    Severity.danger => AppColors.danger,
  };

  Color get textColor => switch (this) {
    Severity.normal => AppColors.successText,
    Severity.vigilance => AppColors.warningText,
    Severity.danger => AppColors.dangerText,
  };

  Color get softColor => switch (this) {
    Severity.normal => AppColors.successSoft,
    Severity.vigilance => AppColors.warningSoft,
    Severity.danger => AppColors.dangerSoft,
  };
}

extension RiskStyle on RiskLevel {
  Color get color => switch (this) {
    RiskLevel.high => AppColors.riskHigh,
    RiskLevel.medium => AppColors.riskMedium,
    RiskLevel.low => AppColors.riskLow,
  };

  Color get softColor => switch (this) {
    RiskLevel.high => const Color(0xFFFDE7E8),
    RiskLevel.medium => AppColors.warningSoft,
    RiskLevel.low => AppColors.primarySoft,
  };

  Color get textColor => switch (this) {
    RiskLevel.high => AppColors.dangerText,
    RiskLevel.medium => AppColors.warningText,
    RiskLevel.low => AppColors.primary,
  };
}

extension TrendStyle on Trend {
  IconData get icon => switch (this) {
    Trend.rising => LucideIcons.trendingUp,
    Trend.stable => LucideIcons.minus,
    Trend.falling => LucideIcons.trendingDown,
  };
}
