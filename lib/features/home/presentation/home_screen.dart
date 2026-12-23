import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/domain/severity.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/severity_style.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/badges.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/headers.dart';
import '../../../core/widgets/level_landscape_card.dart';
import '../../../core/widgets/state_views.dart';
import '../../alerts/presentation/alert_providers.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../emergency/presentation/emergency_providers.dart';
import '../../emergency/presentation/emergency_sheet.dart';
import '../../emergency/presentation/voice_guide.dart';
import '../../water_levels/domain/station.dart';
import '../../water_levels/presentation/station_providers.dart';
import '../../water_levels/presentation/widgets/station_row.dart';
import '../../weather/presentation/weather_providers.dart';
import '../../weather/presentation/weather_style.dart';

/// Accueil (maquettes 6, 7 et 8) : paysage ou l'eau monte au niveau de la station de la zone,
/// niveaux en temps reel, statut de la zone et raccourcis. En danger : SOS, pompiers et consignes.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref
      ..invalidate(stationsProvider)
      ..invalidate(alertsProvider)
      ..invalidate(weatherProvider);
    await ref.read(stationsProvider.future).catchError((_) => const <Station>[]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final commune = ref.watch(userCommuneProvider);
    final stations = ref.watch(stationsProvider);
    final zoneAlert = ref.watch(myZoneActiveAlertProvider);
    final zoneSeverity = ref.watch(myZoneSeverityProvider);
    final danger = ref.watch(inDangerZoneProvider);
    final otherAlerts = ref.watch(activeAlertsProvider).where((a) => a.commune != commune).length;
    final zoneStation = ref.watch(_zoneStationProvider);

    return SkyBackground(
      child: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () => _refresh(ref),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                // En bas : la place du bouton SOS flottant.
                padding: EdgeInsets.fromLTRB(20, 14, 20, danger ? 92 : 28),
                sliver: SliverList.list(
                  children: [
                    const Row(
                      children: [
                        Expanded(child: Align(alignment: Alignment.centerLeft, child: BrandWordmark(text: 'Overflow', fontSize: 21, logoSize: 34))),
                        SizedBox(width: 8),
                        _WeatherChip(),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: _Chip(icon: LucideIcons.mapPin, label: commune, onTap: () => context.go(Routes.zone)),
                    ),
                    const SizedBox(height: 14),
                    if (zoneStation != null)
                      _SituationCard(
                        station: zoneStation,
                        severity: zoneAlert?.severity ?? zoneSeverity ?? zoneStation.severity,
                        onTap: () => zoneAlert != null ? context.push(Routes.alert(zoneAlert.id)) : context.push(Routes.station(zoneStation.id)),
                      )
                    else
                      const SkeletonList(count: 1, itemHeight: 192, padding: EdgeInsets.zero),
                    if (danger) ...[
                      const SizedBox(height: 14),
                      PrimaryButton(label: l.homeSendSos, icon: LucideIcons.siren, color: AppColors.danger, onPressed: () => showEmergencySheet(context, alertId: zoneAlert?.id)),
                      const SizedBox(height: 10),
                      const _FirefightersCard(),
                      const SizedBox(height: 10),
                      const VoiceGuideButton(),
                    ],
                    if (otherAlerts > 0) ...[
                      SizedBox(height: danger ? 10 : 14),
                      _OtherAlertsLink(count: otherAlerts),
                    ],
                    SectionTitle(l.homeRealtimeTitle),
                    AsyncValueView(
                      value: stations,
                      compact: true,
                      onRetry: () => ref.invalidate(stationsProvider),
                      loading: const SkeletonList(count: 3, itemHeight: 64, padding: EdgeInsets.zero),
                      data: (list) => list.isEmpty
                          ? EmptyView(message: l.homeNoStations, icon: LucideIcons.radar, compact: true)
                          : AppCard(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Column(
                                children: [
                                  for (final (i, s) in list.take(3).indexed) ...[
                                    if (i > 0) const CardDivider(),
                                    StationRow(station: s, onTap: () => context.push(Routes.station(s.id))),
                                  ],
                                ],
                              ),
                            ),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () => context.go(Routes.stations),
                        style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 12), minimumSize: const Size(48, 48)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(child: Text(l.homeSeeAllStations, style: AppText.link)),
                            const SizedBox(width: 3),
                            const Icon(LucideIcons.chevronRight, size: 17, color: AppColors.primary),
                          ],
                        ),
                      ),
                    ),
                    SectionTitle(l.homeZoneStatusTitle, padding: const EdgeInsets.fromLTRB(0, 8, 0, 12)),
                    _ZoneStatusCard(commune: commune, severity: zoneAlert?.severity ?? zoneSeverity),
                    const SizedBox(height: 16),
                    const _QuickActions(),
                    const SizedBox(height: 16),
                    AppCard(
                      onTap: () => context.push(Routes.assistant()),
                      child: Row(
                        children: [
                          const IconTile.circle(icon: LucideIcons.sparkles, color: AppColors.primary, background: AppColors.primarySoft, iconSize: 24),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(l.homeAssistantTitle, style: AppText.title),
                                const SizedBox(height: 1),
                                Text(l.homeAssistantSubtitle, style: AppText.caption),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(LucideIcons.chevronRight, size: 18, color: AppColors.textSecondary),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Station montree dans le paysage : la plus inquietante de la zone suivie.
final _zoneStationProvider = Provider<Station?>((ref) {
  final mine = ref.watch(myZoneStationsProvider).value;
  final all = ref.watch(stationsProvider).value;
  final list = (mine == null || mine.isEmpty) ? all : mine;
  if (list == null || list.isEmpty) return null;
  return list.reduce((a, b) {
    if (a.severity != b.severity) return a.severity > b.severity ? a : b;
    return a.fillRatio >= b.fillRatio ? a : b;
  });
});

/// Pastille blanche de l'en-tete (zone suivie, meteo).
class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label, required this.onTap, this.iconSize = 16});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final double iconSize;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    shape: const StadiumBorder(),
    child: InkWell(
      customBorder: const StadiumBorder(),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 40),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: iconSize, color: AppColors.primary),
              const SizedBox(width: 6),
              Flexible(child: Text(label, style: AppText.label.copyWith(fontSize: 12, color: AppColors.textPrimary, fontWeight: FontWeight.w600))),
            ],
          ),
        ),
      ),
    ),
  );
}

class _WeatherChip extends ConsumerWidget {
  const _WeatherChip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = ref.watch(weatherProvider).value;
    return _Chip(
      icon: w?.today.condition.icon ?? LucideIcons.cloudSun,
      iconSize: 18,
      label: w == null ? context.l10n.homeQuickWeather : '${w.today.maxC.round()}°',
      onTap: () => context.go(Routes.weather),
    );
  }
}

/// Carte "Situation actuelle" : l'eau monte dans le paysage jusqu'au niveau de la station de la zone.
class _SituationCard extends ConsumerWidget {
  const _SituationCard({required this.station, required this.severity, required this.onTap});

  final Station station;
  final Severity severity;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final s = station;
    final history = ref.watch(stationHistoryProvider(s.id)).value;
    final trend = switch (s.trend) {
      Trend.rising => l.trendRising,
      Trend.stable => l.trendStable,
      Trend.falling => l.trendFalling,
    }.toLowerCase();
    final title = switch (severity) {
      Severity.normal => l.homeNoAlert,
      Severity.vigilance => l.homeVigilanceActive,
      Severity.danger => l.homeAlertActive,
    };
    final above = (s.levelCm - s.dangerCm).round();
    final nextThreshold = severity == Severity.normal ? s.vigilanceCm : s.dangerCm;
    return LevelLandscapeCard(
      levelCm: s.levelCm,
      severity: severity,
      trend: s.trend,
      overline: l.homeSituation,
      title: title,
      place: severity == Severity.danger && above > 0 ? l.homeAboveDanger(above) : l.homeStationTrend(s.name, trend),
      updated: l.commonUpdatedAt(Fmt.time(s.updatedAt)),
      thresholdCm: nextThreshold,
      thresholdLabel: severity == Severity.normal ? l.homeThresholdVigilance(s.vigilanceCm.round()) : l.homeThresholdDanger(s.dangerCm.round()),
      // Dernieres mesures, terminees par la mesure en direct.
      history: [for (final r in (history ?? const <WaterReading>[]).reversed.skip(1).take(13).toList().reversed) r.levelCm, if (history != null) s.levelCm],
      onTap: onTap,
      action: severity == Severity.normal ? null : _ListenButton(onTap: () => context.push(Routes.guide)),
    );
  }
}

/// Bouton rond "Ecouter les consignes", pose dans l'eau de la carte.
class _ListenButton extends StatelessWidget {
  const _ListenButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: context.l10n.homeListenGuidance,
    child: Material(
      color: Colors.white.withValues(alpha: 0.18),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: const SizedBox(width: 48, height: 48, child: Icon(LucideIcons.volume2, size: 23, color: Colors.white)),
      ),
    ),
  );
}

/// "Vous etes dans une zone inondee ? Appelez les sapeurs-pompiers 180" : appel direct.
class _FirefightersCard extends StatelessWidget {
  const _FirefightersCard();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AppCard(
      onTap: () => callNumber('180'),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          const IconTile.circle(icon: LucideIcons.phoneCall, color: Colors.white, background: AppColors.success, size: 46, iconSize: 21),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.emergencyBannerTitle, style: AppText.title),
                const SizedBox(height: 1),
                Text(l.homeCallFirefighters, style: AppText.caption),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text('180', style: AppText.h2.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
        ],
      ),
    );
  }
}

class _OtherAlertsLink extends StatelessWidget {
  const _OtherAlertsLink({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xFFFDE7E8),
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => context.go(Routes.alerts),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            const Icon(LucideIcons.triangleAlert, size: 19, color: AppColors.dangerText),
            const SizedBox(width: 10),
            Expanded(child: Text(context.l10n.homeOtherAlerts(count), style: AppText.title.copyWith(fontSize: 14, color: AppColors.dangerText))),
            const SizedBox(width: 6),
            const Icon(LucideIcons.chevronRight, size: 18, color: AppColors.dangerText),
          ],
        ),
      ),
    ),
  );
}

class _ZoneStatusCard extends StatelessWidget {
  const _ZoneStatusCard({required this.commune, required this.severity});
  final String commune;
  final Severity? severity;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = severity ?? Severity.normal;
    final subtitle = switch (s) {
      Severity.normal => l.homeZoneNoFlood,
      Severity.vigilance => l.homeZoneVigilance,
      Severity.danger => l.homeZoneDanger,
    };
    final normal = s == Severity.normal;
    return AppCard(
      onTap: () => context.go(Routes.mapFocus(zone: commune)),
      child: Row(
        children: [
          IconTile.circle(icon: LucideIcons.target, color: normal ? AppColors.primary : s.textColor, background: normal ? AppColors.primarySoft : s.softColor, iconSize: 24),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(commune, style: AppText.title.copyWith(fontSize: 16)),
                const SizedBox(height: 1),
                Text(subtitle, style: AppText.caption),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SeverityBadge(s),
        ],
      ),
    );
  }
}

/// Huit raccourcis en deux lignes de quatre.
class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final actions = [
      (LucideIcons.cloudRain, l.homeQuickWeather, () => context.go(Routes.weather)),
      (LucideIcons.box, l.homeQuick3d, () => context.push(Routes.twin())),
      (LucideIcons.sparkles, l.homeQuickAssistant, () => context.push(Routes.assistant())),
      (LucideIcons.camera, l.homeQuickReport, () => context.push(Routes.newReport)),
      (LucideIcons.route, l.homeQuickSafeRoute, () => context.push(Routes.safeRoute)),
      (LucideIcons.housePlus, l.homeQuickShelters, () => context.push(Routes.shelters)),
      (LucideIcons.users, l.homeQuickFamily, () => context.push(Routes.family)),
      (LucideIcons.backpack, l.homeQuickKit, () => context.push(Routes.kit)),
    ];
    Widget item((IconData, String, VoidCallback) a) => InkWell(
      onTap: a.$3,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
              child: Icon(a.$1, color: AppColors.primary, size: 23),
            ),
            const SizedBox(height: 7),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(a.$2, maxLines: 1, style: AppText.label.copyWith(fontSize: 12, color: AppColors.textPrimary)),
              ),
            ),
          ],
        ),
      ),
    );
    return AppCard(
      padding: const EdgeInsets.fromLTRB(6, 18, 6, 16),
      child: Column(
        children: [
          for (var row = 0; row < 2; row++) ...[
            if (row > 0) const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [for (var i = row * 4; i < row * 4 + 4; i++) Expanded(child: item(actions[i]))],
            ),
          ],
        ],
      ),
    );
  }
}
