import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/domain/severity.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/headers.dart';
import '../../../core/widgets/level_landscape_card.dart';
import '../../../core/widgets/pill_chips.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../water_levels/presentation/station_providers.dart';
import '../domain/awareness_article.dart';
import '../domain/flood_alert.dart';
import 'alert_providers.dart';
import 'alert_style.dart';

enum AlertsFilter {
  all,
  myZone,
  floods,
  tips;

  static AlertsFilter fromName(String? v) => switch (v) {
    'zone' => AlertsFilter.myZone,
    'floods' => AlertsFilter.floods,
    'tips' => AlertsFilter.tips,
    _ => AlertsFilter.all,
  };
}

/// Onglet Alertes : historique (maquette 17) et sensibilisation (maquette 19)
/// partagent la meme rangee de filtres ; le filtre Conseils affiche la sensibilisation.
class AlertsScreen extends ConsumerStatefulWidget {
  const AlertsScreen({super.key, this.initialFilter = AlertsFilter.all});
  final AlertsFilter initialFilter;

  @override
  ConsumerState<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends ConsumerState<AlertsScreen> {
  late var _filter = widget.initialFilter;

  @override
  void didUpdateWidget(AlertsScreen old) {
    super.didUpdateWidget(old);
    if (old.initialFilter != widget.initialFilter) _filter = widget.initialFilter;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final tips = _filter == AlertsFilter.tips;
    return SkyBackground(
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PageHeader(title: tips ? l.alertsAwarenessTitle : l.alertsHistoryTitle, onBack: () => context.go(Routes.home)),
            PillChips<AlertsFilter>(
              items: [
                (AlertsFilter.all, l.alertsFilterAll),
                (AlertsFilter.myZone, l.alertsFilterMyZone),
                (AlertsFilter.floods, l.alertsFilterFloods),
                (AlertsFilter.tips, l.alertsFilterTips),
              ],
              selected: _filter,
              onSelected: (f) => setState(() => _filter = f),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: tips ? const _ArticlesList(key: ValueKey('tips')) : _AlertsList(key: ValueKey(_filter), filter: _filter),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AlertsList extends ConsumerWidget {
  const _AlertsList({super.key, required this.filter});
  final AlertsFilter filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final commune = ref.watch(userCommuneProvider);
    return AsyncValueView(
      value: ref.watch(alertsProvider),
      onRetry: () => ref.invalidate(alertsProvider),
      data: (all) {
        final list = all.where((a) {
          return switch (filter) {
            AlertsFilter.myZone => a.commune == commune,
            AlertsFilter.floods => a.kind == AlertKind.flood,
            _ => true,
          };
        }).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

        // L'alerte en cours (celle de ma zone d'abord) est mise en avant au-dessus de l'historique.
        final active = list.where((a) => a.active && a.kind != AlertKind.ended).toList()..sort((a, b) => (b.commune == commune ? 1 : 0) - (a.commune == commune ? 1 : 0));
        final featured = active.firstOrNull;
        final history = [for (final a in list) if (a != featured) a];
        final groups = _groupByDay(history, DateTime.now());

        return RefreshIndicator(
          onRefresh: () => ref.refresh(alertsProvider.future),
          child: list.isEmpty
              ? ListView(
                  children: [
                    const SizedBox(height: 60),
                    EmptyView(message: filter == AlertsFilter.myZone ? l.alertsEmptyZone : l.alertsEmpty, icon: LucideIcons.bellRing),
                  ],
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  children: [
                    if (featured != null) _ActiveAlertCard(alert: featured),
                    for (final g in groups) ...[
                      GroupLabel(g.label),
                      AppCard(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Column(
                          children: [
                            for (final (i, a) in g.alerts.indexed) ...[
                              if (i > 0) const CardDivider(),
                              AlertTile(alert: a, time: g.byMonth ? l.alertsDayTime(a.createdAt.toLocal().day, Fmt.time(a.createdAt)) : Fmt.time(a.createdAt)),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
        );
      },
    );
  }
}

/// Groupe de l'historique : un jour du mois en cours, ou un mois entier pour les plus anciennes.
typedef _Group = ({String label, bool byMonth, List<FloodAlert> alerts});

List<_Group> _groupByDay(List<FloodAlert> alerts, DateTime now) {
  final day = DateFormat('d MMMM', 'fr');
  final month = DateFormat('MMMM', 'fr');
  final groups = <_Group>[];
  for (final a in alerts) {
    final d = a.createdAt.toLocal();
    final byMonth = d.year != now.year || d.month != now.month;
    var label = byMonth ? month.format(d) : day.format(d);
    if (byMonth) label = label[0].toUpperCase() + label.substring(1);
    if (groups.isNotEmpty && groups.last.label == label) {
      groups.last.alerts.add(a);
    } else {
      groups.add((label: label, byMonth: byMonth, alerts: [a]));
    }
  }
  return groups;
}

/// Alerte en cours : la carte paysage du niveau, rouge ou orange selon la gravite.
class _ActiveAlertCard extends ConsumerWidget {
  const _ActiveAlertCard({required this.alert});
  final FloodAlert alert;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final station = alert.stationId == null ? null : ref.watch(stationByIdProvider(alert.stationId!)).value;
    final level = station?.levelCm ?? alert.levelCm;
    if (level == null) return const SizedBox.shrink();
    final severity = alert.severity == Severity.normal ? Severity.vigilance : alert.severity;
    final danger = station?.dangerCm;
    final vigilance = station?.vigilanceCm;
    final trend = station?.trend ?? alert.trend;
    final where = alert.place.isEmpty ? alert.commune : alert.place;

    return LevelLandscapeCard(
      levelCm: level,
      severity: severity,
      trend: trend,
      overline: l.alertsActiveBadge,
      title: alert.kind == AlertKind.flood ? l.alertsActiveFlood(alert.commune) : l.alertsActiveWarning(alert.commune),
      place: l.homeStationTrend(where, trend.label(l).toLowerCase()),
      updated: l.alertsSince(Fmt.time(alert.createdAt)),
      thresholdCm: severity == Severity.danger || vigilance == null ? (danger ?? level) : vigilance,
      thresholdLabel: severity == Severity.danger || vigilance == null
          ? l.homeThresholdDanger((danger ?? level).round())
          : l.homeThresholdVigilance(vigilance.round()),
      onTap: () => context.push(Routes.alert(alert.id)),
      action: const _ArrowBadge(),
    );
  }
}

class _ArrowBadge extends StatelessWidget {
  const _ArrowBadge();

  @override
  Widget build(BuildContext context) => Container(
    width: 48,
    height: 48,
    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.18), shape: BoxShape.circle),
    child: const Icon(LucideIcons.arrowRight, size: 23, color: Colors.white),
  );
}

/// Ligne de l'historique : pastille ronde, type d'alerte, lieu et heure.
class AlertTile extends StatelessWidget {
  const AlertTile({super.key, required this.alert, required this.time});
  final FloodAlert alert;
  final String time;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        // Une fin d'alerte mene aux conseils d'apres inondation (maquette 41).
        onTap: () => context.push(alert.kind == AlertKind.ended ? Routes.afterFlood : Routes.alert(alert.id)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              IconTile.circle(icon: alert.kind.icon, color: alert.kind.color, background: alert.kind.softColor, iconSize: 24),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(alert.kind.label(l), style: AppText.title.copyWith(fontSize: 15.5)),
                    const SizedBox(height: 1),
                    Text(alert.location.replaceFirst(' - ', ', '), style: AppText.body.copyWith(fontSize: 13), maxLines: 2, overflow: TextOverflow.ellipsis),
                    Text(time, style: AppText.caption.copyWith(fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(LucideIcons.chevronRight, size: 20, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArticlesList extends ConsumerWidget {
  const _ArticlesList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return AsyncValueView(
      value: ref.watch(articlesProvider),
      onRetry: () => ref.invalidate(articlesProvider),
      loading: const SkeletonList(itemHeight: 110),
      data: (list) => RefreshIndicator(
        onRefresh: () => ref.refresh(articlesProvider.future),
        child: list.isEmpty
            ? ListView(children: [const SizedBox(height: 60), EmptyView(message: l.awarenessEmpty, icon: LucideIcons.lightbulb)])
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: 14),
                itemBuilder: (_, i) => i == 0 ? _FeaturedArticleCard(article: list[i]) : _ArticleCard(article: list[i]),
              ),
      ),
    );
  }
}

/// Premier article : grande photo puis le texte.
class _FeaturedArticleCard extends StatelessWidget {
  const _FeaturedArticleCard({required this.article});
  final AwarenessArticle article;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: () => context.push(Routes.article(article.id)),
    padding: EdgeInsets.zero,
    radius: 26,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: 208, child: ArticlePhoto(icon: article.icon, alignment: const Alignment(0, -0.32))),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(article.title, style: AppText.h3.copyWith(fontSize: 18.5)),
              const SizedBox(height: 5),
              Text(article.summary, style: AppText.bodyMuted.copyWith(fontSize: 13)),
              const SizedBox(height: 5),
              Text(Fmt.date(article.publishedAt), style: AppText.caption.copyWith(fontSize: 11.5, color: AppColors.textMuted)),
            ],
          ),
        ),
      ],
    ),
  );
}

class _ArticleCard extends StatelessWidget {
  const _ArticleCard({required this.article});
  final AwarenessArticle article;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: () => context.push(Routes.article(article.id)),
    padding: const EdgeInsets.all(12),
    child: Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(width: 96, height: 96, child: ArticlePhoto(icon: article.icon)),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(article.title, style: AppText.title.copyWith(fontSize: 15, fontWeight: FontWeight.w700, height: 1.28)),
              const SizedBox(height: 4),
              Text(article.summary, style: AppText.bodyMuted.copyWith(fontSize: 12.5), maxLines: 3, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              Text(Fmt.date(article.publishedAt), style: AppText.caption.copyWith(fontSize: 11.5, color: AppColors.textMuted)),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Photo d'un article selon son theme ; les niveaux de vigilance sont illustres par trois pastilles.
class ArticlePhoto extends StatelessWidget {
  const ArticlePhoto({super.key, required this.icon, this.alignment = Alignment.center});
  final ArticleIcon icon;
  final Alignment alignment;

  static String? assetFor(ArticleIcon icon) => switch (icon) {
    ArticleIcon.waste => 'assets/images/design/dechets.jpg',
    ArticleIcon.shield => 'assets/images/design/rue_pluie.jpg',
    ArticleIcon.warning => 'assets/images/design/route_inondee.jpg',
    ArticleIcon.kit => 'assets/images/design/kit.jpg',
    ArticleIcon.drain => 'assets/images/design/caniveau.jpg',
    ArticleIcon.levels => null,
  };

  @override
  Widget build(BuildContext context) {
    final asset = assetFor(icon);
    if (asset == null) {
      return const ColoredBox(
        color: AppColors.surfaceMuted,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(LucideIcons.circleCheck, size: 20, color: AppColors.success),
            SizedBox(width: 8),
            Icon(LucideIcons.triangleAlert, size: 20, color: AppColors.warningText),
            SizedBox(width: 8),
            Icon(LucideIcons.octagonAlert, size: 20, color: AppColors.danger),
          ],
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, box) => Image.asset(
        asset,
        fit: BoxFit.cover,
        alignment: alignment,
        cacheWidth: box.maxWidth.isFinite && box.maxWidth > 0 ? (box.maxWidth * MediaQuery.devicePixelRatioOf(context)).round() : null,
        excludeFromSemantics: true,
      ),
    );
  }
}
