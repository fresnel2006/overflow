import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/headers.dart';
import '../../../core/widgets/state_views.dart';
import '../domain/citizen_report.dart';
import 'report_providers.dart';
import 'report_style.dart';
import 'reports_screen.dart' show ReportPhoto, ReportProgress;

/// Suivi d'un signalement (maquette 29) : photo en haut, feuille blanche avec l'avancement
/// en quatre etapes, la description et l'historique de traitement.
class ReportDetailScreen extends ConsumerWidget {
  const ReportDetailScreen({super.key, required this.reportId});
  final String reportId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final report = ref.watch(reportByIdProvider(reportId));
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: AsyncValueView(
        value: report,
        onRetry: () => ref.invalidate(reportByIdProvider(reportId)),
        data: (r) {
          final hasPhoto = r.localPhotoPath != null || r.photoUrl != null;
          final top = MediaQuery.paddingOf(context).top;
          final sheet = _Sheet(report: r);
          if (!hasPhoto) {
            return SkyBackground(
              child: SafeArea(
                child: Column(
                  children: [
                    PageHeader(title: l.reportDetailTitle, fallback: Routes.reports),
                    Expanded(child: SingleChildScrollView(child: sheet)),
                  ],
                ),
              ),
            );
          }
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light,
            child: Stack(
              children: [
                SingleChildScrollView(
                  child: Stack(
                    children: [
                      SizedBox(height: 316, width: double.infinity, child: ReportPhoto(report: r)),
                      Padding(
                        padding: const EdgeInsets.only(top: 286),
                        child: DecoratedBox(
                          decoration: const BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
                          child: sheet,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 20,
                  top: top + 22,
                  child: CircleIconButton(
                    icon: LucideIcons.arrowLeft,
                    size: 46,
                    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                    onPressed: () => context.canPop() ? context.pop() : context.go(Routes.reports),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet({required this.report});
  final CitizenReport report;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final r = report;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 26, 20, 28 + MediaQuery.paddingOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(r.type.label(l), style: AppText.h1.copyWith(fontSize: 27, height: 1.2)),
          const SizedBox(height: 6),
          Text(l.reportPlaceDate(r.commune, Fmt.date(r.createdAt), Fmt.time(r.createdAt)), style: AppText.bodyMuted.copyWith(fontSize: 14.5)),
          const SizedBox(height: 14),
          ReportProgress(status: r.status),
          const SizedBox(height: 8),
          Text(r.status.label(l), style: AppText.title.copyWith(fontSize: 15.5, color: r.status.color)),
          if (r.description.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(20)),
              child: Text(r.description, style: AppText.body.copyWith(fontSize: 15, height: 1.55)),
            ),
          ],
          const SizedBox(height: 24),
          Text(l.reportDetailHistory, style: AppText.h3),
          const SizedBox(height: 14),
          _Timeline(report: r),
        ],
      ),
    );
  }
}

/// Historique, du plus recent au plus ancien ; l'etape attendue apparait grisee en tete.
class _Timeline extends StatelessWidget {
  const _Timeline({required this.report});
  final CitizenReport report;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final events = report.history.isEmpty ? [ReportStatusEvent(report.status, report.createdAt)] : report.history;
    final ordered = [...events]..sort((a, b) => b.at.compareTo(a.at));
    final next = report.status.next;
    final rows = <Widget>[
      if (next != null) _Step(icon: next.icon, color: const Color(0xFFE1EAF4), iconColor: AppColors.textSecondary, title: next.label(l), subtitle: l.reportNextNotify, muted: true, last: false),
      for (final (i, e) in ordered.indexed)
        _Step(
          icon: e.status.icon,
          color: e.status.dotColor,
          iconColor: Colors.white,
          title: e.status.label(l),
          subtitle: l.reportDateTime(Fmt.date(e.at), Fmt.time(e.at)),
          note: e.note,
          last: i == ordered.length - 1,
        ),
    ];
    return Column(children: rows);
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.icon, required this.color, required this.iconColor, required this.title, required this.subtitle, required this.last, this.note, this.muted = false});
  final IconData icon;
  final Color color;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String? note;
  final bool last;
  final bool muted;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: Icon(icon, size: 19, color: iconColor),
            ),
            if (!last)
              Expanded(
                child: Container(
                  width: 3,
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xFFD3E2F3), borderRadius: BorderRadius.circular(2)),
                ),
              ),
          ],
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: 1, bottom: last ? 0 : 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.title.copyWith(fontSize: 15.5, color: muted ? AppColors.textSecondary : AppColors.textPrimary)),
                Text(subtitle, style: AppText.bodyMuted.copyWith(fontSize: 13)),
                if (note != null) ...[const SizedBox(height: 4), Text(note!, style: AppText.body.copyWith(fontSize: 14, height: 1.55))],
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
