import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../domain/citizen_report.dart';

extension ReportTypeStyle on ReportType {
  String label(AppLocalizations l) => switch (this) {
    ReportType.blockedDrain => l.reportTypeBlockedDrain,
    ReportType.floodedRoad => l.reportTypeFloodedRoad,
    ReportType.other => l.reportTypeOther,
  };

  IconData get icon => switch (this) {
    ReportType.blockedDrain => LucideIcons.trash2,
    ReportType.floodedRoad => LucideIcons.waves,
    ReportType.other => LucideIcons.circleAlert,
  };

  /// Icone de la tuile du formulaire.
  IconData get tileIcon => switch (this) {
    ReportType.blockedDrain => LucideIcons.trash2,
    ReportType.floodedRoad => LucideIcons.waves,
    ReportType.other => LucideIcons.ellipsis,
  };
}

extension ReportStatusStyle on ReportStatus {
  String label(AppLocalizations l) => switch (this) {
    ReportStatus.sent => l.reportStatusSent,
    ReportStatus.inReview => l.reportStatusInReview,
    ReportStatus.inProgress => l.reportStatusInProgress,
    ReportStatus.resolved => l.reportStatusResolved,
    ReportStatus.rejected => l.reportStatusRejected,
  };

  Color get color => switch (this) {
    ReportStatus.sent => AppColors.primary,
    ReportStatus.inReview => AppColors.warningText,
    ReportStatus.inProgress => AppColors.warningText,
    ReportStatus.resolved => AppColors.successText,
    ReportStatus.rejected => AppColors.textSecondary,
  };

  Color get softColor => switch (this) {
    ReportStatus.sent => AppColors.primarySoft,
    ReportStatus.inReview => AppColors.warningSoft,
    ReportStatus.inProgress => AppColors.warningSoft,
    ReportStatus.resolved => AppColors.successSoft,
    ReportStatus.rejected => AppColors.surfaceMuted,
  };

  IconData get icon => switch (this) {
    ReportStatus.sent => LucideIcons.send,
    ReportStatus.inReview => LucideIcons.search,
    ReportStatus.inProgress => LucideIcons.hardHat,
    ReportStatus.resolved => LucideIcons.check,
    ReportStatus.rejected => LucideIcons.x,
  };

  /// Pastille de l'historique.
  Color get dotColor => switch (this) {
    ReportStatus.sent || ReportStatus.inReview => AppColors.primary,
    ReportStatus.inProgress => const Color(0xFFE09A00),
    ReportStatus.resolved => AppColors.success,
    ReportStatus.rejected => AppColors.textMuted,
  };

  /// Etape suivante attendue, null une fois le traitement termine.
  ReportStatus? get next => switch (this) {
    ReportStatus.sent => ReportStatus.inReview,
    ReportStatus.inReview => ReportStatus.inProgress,
    ReportStatus.inProgress => ReportStatus.resolved,
    ReportStatus.resolved || ReportStatus.rejected => null,
  };

  /// Nombre de segments remplis sur quatre.
  int get step => switch (this) {
    ReportStatus.sent => 1,
    ReportStatus.inReview => 2,
    ReportStatus.inProgress => 3,
    ReportStatus.resolved => 4,
    ReportStatus.rejected => 2,
  };

  Color get barColor => switch (this) {
    ReportStatus.sent => AppColors.primary,
    ReportStatus.inReview || ReportStatus.inProgress => AppColors.warning,
    ReportStatus.resolved => AppColors.success,
    ReportStatus.rejected => AppColors.textMuted,
  };
}
