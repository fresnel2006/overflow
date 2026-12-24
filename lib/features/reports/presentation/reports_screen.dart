import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/headers.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/water_waves.dart';
import '../domain/citizen_report.dart';
import 'report_providers.dart';
import 'report_style.dart';

/// Onglet Signalement (maquette 26) : grande carte "Signaler un probleme", suivi de mes
/// signalements avec leur avancement, et acces aux actions de quartier.
class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final reports = ref.watch(myReportsProvider);
    return SkyBackground(
      child: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(myReportsProvider.future),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: PageHeader(title: l.reportTabTitle, showBack: false)),
              const SliverPadding(padding: EdgeInsets.symmetric(horizontal: 20), sliver: SliverToBoxAdapter(child: _ReportCta())),
              SliverToBoxAdapter(
                child: Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: SectionTitle(l.reportMyReports)),
              ),
              ...switch (reports) {
                AsyncValue(hasValue: true, :final value) =>
                  value!.isEmpty
                      ? [SliverToBoxAdapter(child: EmptyView(message: l.reportEmpty, icon: LucideIcons.fileText))]
                      : [
                          SliverPadding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            sliver: SliverList.separated(
                              itemCount: value.length,
                              separatorBuilder: (_, _) => const SizedBox(height: 14),
                              itemBuilder: (_, i) => ReportTile(report: value[i]),
                            ),
                          ),
                        ],
                AsyncValue(:final error?) => [SliverToBoxAdapter(child: ErrorView(error: error, compact: true, onRetry: () => ref.invalidate(myReportsProvider)))],
                _ => [const SliverToBoxAdapter(child: SkeletonList(count: 3))],
              },
              const SliverPadding(padding: EdgeInsets.fromLTRB(20, 28, 20, 28), sliver: SliverToBoxAdapter(child: _CommunityCard())),
            ],
          ),
        ),
      ),
    );
  }
}

/// Grande carte bleue : appareil photo en haut, "Prendre une photo" pose dans l'eau.
class _ReportCta extends StatelessWidget {
  const _ReportCta();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppRadius.xl), boxShadow: AppShadows.water),
      child: Material(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(Routes.newReport),
          child: Ink(
            decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF155FB6), Color(0xFF3B92E2)])),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 22, 14, 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l.reportCtaTitle, style: AppText.h2.copyWith(color: Colors.white, fontSize: 22)),
                            const SizedBox(height: 6),
                            Text(l.reportCtaSubtitle, style: AppText.body.copyWith(color: Colors.white, fontSize: 14.5, height: 1.45)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        width: 72,
                        height: 72,
                        margin: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: Colors.white.withValues(alpha: 0.22), spreadRadius: 7)],
                        ),
                        child: const Icon(LucideIcons.camera, size: 30, color: AppColors.primary),
                      ),
                    ],
                  ),
                ),
                WaterWaves(
                  height: 92,
                  crest: 22,
                  padding: const EdgeInsets.fromLTRB(22, 0, 22, 16),
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(child: Text(l.reportTakePhoto, style: AppText.title.copyWith(color: Colors.white, fontSize: 16))),
                        const SizedBox(width: 8),
                        const Icon(LucideIcons.arrowRight, size: 20, color: Colors.white),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Acces aux actions collectives du quartier (curage, nettoyage).
class _CommunityCard extends StatelessWidget {
  const _CommunityCard();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Material(
      color: AppColors.primarySoft,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(Routes.community),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              IconTile.circle(icon: LucideIcons.users, color: AppColors.primary, background: AppColors.surface),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.reportCommunityTitle, style: AppText.title.copyWith(fontSize: 16)),
                    const SizedBox(height: 2),
                    Text(l.reportCommunitySubtitle, style: AppText.bodyMuted.copyWith(fontSize: 13.5)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(LucideIcons.chevronRight, size: 22, color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }
}

class ReportTile extends StatelessWidget {
  const ReportTile({super.key, required this.report});
  final CitizenReport report;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AppCard(
      onTap: () => context.push(Routes.report(report.id)),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          ReportThumb(report: report, size: 92),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(report.type.label(l), style: AppText.title.copyWith(fontSize: 17)),
                const SizedBox(height: 2),
                Text('${report.commune}, ${Fmt.date(report.createdAt)}', style: AppText.bodyMuted.copyWith(fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 8),
                ReportProgress(status: report.status),
                const SizedBox(height: 6),
                Text(report.status.label(l), style: AppText.title.copyWith(fontSize: 14, color: report.status.color)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(LucideIcons.chevronRight, size: 20, color: AppColors.textSecondary),
        ],
      ),
    );
  }
}

/// Avancement en quatre segments : envoye, examine, intervention, resolu.
class ReportProgress extends StatelessWidget {
  const ReportProgress({super.key, required this.status});
  final ReportStatus status;

  @override
  Widget build(BuildContext context) {
    final done = status.step;
    return ExcludeSemantics(
      child: Row(
        children: [
          for (var i = 0; i < 4; i++) ...[
            if (i > 0) const SizedBox(width: 5),
            Expanded(
              child: Container(
                height: 6,
                decoration: BoxDecoration(color: i < done ? status.barColor : AppColors.divider, borderRadius: BorderRadius.circular(3)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Miniature : photo locale, photo distante (ou image d'exemple en demonstration), sinon icone du type.
class ReportThumb extends StatelessWidget {
  const ReportThumb({super.key, required this.report, this.size = 56});
  final CitizenReport report;
  final double size;

  @override
  Widget build(BuildContext context) {
    final radius = size >= 80 ? 16.0 : 12.0;
    final fallback = IconTile(icon: report.type.icon, color: AppColors.primary, background: AppColors.primarySoft, size: size, radius: radius, iconSize: size * 0.4);
    final cache = (size * MediaQuery.devicePixelRatioOf(context)).round();
    Widget? image;
    final url = report.photoUrl;
    if (report.localPhotoPath != null) {
      image = Image.file(File(report.localPhotoPath!), fit: BoxFit.cover, cacheWidth: cache, errorBuilder: (_, _, _) => fallback);
    } else if (url != null && url.startsWith('asset:')) {
      image = Image.asset(url.substring(6), fit: BoxFit.cover, cacheWidth: cache, errorBuilder: (_, _, _) => fallback);
    } else if (url != null) {
      image = Image.network(url, fit: BoxFit.cover, cacheWidth: cache, errorBuilder: (_, _, _) => fallback);
    }
    if (image == null) return fallback;
    return ClipRRect(borderRadius: BorderRadius.circular(radius), child: SizedBox(width: size, height: size, child: image));
  }
}

/// Grande photo d'un signalement (photo locale, distante ou d'exemple en demonstration).
class ReportPhoto extends StatelessWidget {
  const ReportPhoto({super.key, required this.report});
  final CitizenReport report;

  @override
  Widget build(BuildContext context) {
    final cache = (MediaQuery.sizeOf(context).width * MediaQuery.devicePixelRatioOf(context)).round();
    const fallback = ColoredBox(color: AppColors.surfaceMuted, child: Center(child: Icon(LucideIcons.image, color: AppColors.textMuted)));
    final url = report.photoUrl;
    if (report.localPhotoPath != null) {
      return Image.file(File(report.localPhotoPath!), fit: BoxFit.cover, cacheWidth: cache, errorBuilder: (_, _, _) => fallback);
    }
    if (url != null && url.startsWith('asset:')) {
      return Image.asset(url.substring(6), fit: BoxFit.cover, cacheWidth: cache, errorBuilder: (_, _, _) => fallback);
    }
    if (url != null) return Image.network(url, fit: BoxFit.cover, cacheWidth: cache, errorBuilder: (_, _, _) => fallback);
    return fallback;
  }
}
