import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/config/app_config.dart';
import '../../../core/domain/severity.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/map_style.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/headers.dart';
import '../../../core/widgets/level_landscape_card.dart';
import '../../../core/widgets/state_views.dart';
import '../domain/station.dart';
import 'station_providers.dart';
import 'widgets/level_chart.dart';

/// Detail d'une station (maquette 24) : carte paysage du niveau, courbe 24 h avec seuils,
/// vue satellite de l'emplacement, capteur, acces 3D et carte.
class StationDetailScreen extends ConsumerWidget {
  const StationDetailScreen({super.key, required this.stationId});
  final String stationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final station = ref.watch(stationByIdProvider(stationId));
    final s = station.value;
    return Scaffold(
      body: SkyBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              PageHeader(
                title: s?.name ?? context.l10n.stationsTitle,
                subtitle: s == null
                    ? null
                    : Row(
                        children: [
                          const Icon(LucideIcons.mapPin, size: 16, color: AppColors.primary),
                          const SizedBox(width: 6),
                          Expanded(child: Text('${s.commune} - ${s.place}', style: AppText.bodyMuted.copyWith(fontSize: 14))),
                        ],
                      ),
              ),
              Expanded(
                child: AsyncValueView<Station?>(
                  value: station,
                  onRetry: () => ref.invalidate(stationsProvider),
                  data: (s) => s == null ? const ErrorView(error: NotFoundException()) : _Body(station: s),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.station});
  final Station station;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final s = station;
    final history = ref.watch(stationHistoryProvider(s.id));
    final severity = s.severity;
    final trend = s.trend.label(l).toLowerCase();
    final danger = severity == Severity.danger;
    final normal = severity == Severity.normal;
    final gap = ((normal ? s.vigilanceCm : s.dangerCm) - s.levelCm).round();

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(stationsProvider);
        ref.invalidate(stationHistoryProvider(s.id));
      },
      child: ListView(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 28 + MediaQuery.paddingOf(context).bottom),
        children: [
          LevelLandscapeCard(
            levelCm: s.levelCm,
            severity: severity,
            trend: s.trend,
            overline: severity.label(l),
            title: l.stationTrendTitle(trend),
            place: danger
                ? l.homeAboveDanger((s.levelCm - s.dangerCm).round())
                : normal
                ? l.stationBeforeVigilance(gap)
                : l.stationBeforeDanger(gap),
            updated: l.commonUpdatedAt(Fmt.time(s.updatedAt)),
            thresholdCm: normal ? s.vigilanceCm : s.dangerCm,
            thresholdLabel: normal ? l.homeThresholdVigilance(s.vigilanceCm.round()) : l.homeThresholdDanger(s.dangerCm.round()),
            history: [for (final r in (history.value ?? const <WaterReading>[]).reversed.skip(1).take(13).toList().reversed) r.levelCm, if (history.hasValue) s.levelCm],
          ),
          SectionTitle(l.station24h),
          AppCard(
            padding: EdgeInsets.zero,
            child: AsyncValueView(
              value: history,
              compact: true,
              onRetry: () => ref.invalidate(stationHistoryProvider(s.id)),
              loading: const SizedBox(height: 230, child: LoadingView()),
              data: (readings) => readings.length < 2
                  ? Padding(padding: const EdgeInsets.all(16), child: EmptyView(message: l.stationNoHistory, icon: LucideIcons.chartLine, compact: true))
                  : LevelChart(readings: readings, vigilanceCm: s.vigilanceCm, dangerCm: s.dangerCm),
            ),
          ),
          SectionTitle(l.stationInfo),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SizedBox(height: 166, child: _LocationMap(lat: s.lat, lon: s.lon)),
                const SizedBox(height: 4),
                _InfoRow(
                  icon: LucideIcons.radio,
                  label: l.stationSensor,
                  value: s.online ? l.stationSensorOnline : l.stationSensorOffline,
                  valueColor: s.online ? AppColors.successText : AppColors.dangerText,
                ),
                if (s.batteryPct != null) ...[
                  const CardDivider(),
                  _InfoRow(
                    icon: s.batteryPct! < 25 ? LucideIcons.batteryLow : LucideIcons.batteryMedium,
                    label: l.stationBattery,
                    value: '${s.batteryPct} %',
                    valueColor: s.batteryPct! < 25 ? AppColors.dangerText : null,
                  ),
                ],
                const CardDivider(),
                _InfoRow(icon: LucideIcons.clock, label: l.stationLastUpdate, value: Fmt.time(s.updatedAt)),
                const CardDivider(),
                _InfoRow(icon: LucideIcons.waves, label: l.stationAboveStreet, value: Fmt.meters(s.waterAboveStreetM)),
                const CardDivider(),
                _InfoRow(icon: LucideIcons.mapPin, label: l.stationLocation, value: '${s.lat.toStringAsFixed(4)}, ${s.lon.toStringAsFixed(4)}'),
                const SizedBox(height: 4),
              ],
            ),
          ),
          const SizedBox(height: 22),
          PrimaryButton(label: l.stationView3d, icon: LucideIcons.box, onPressed: () => context.push(Routes.twin(site: s.twinSiteId, station: s.id))),
          const SizedBox(height: 10),
          OutlinePillButton(
            label: l.stationSeeOnMap,
            leading: const Icon(LucideIcons.map, size: 19, color: AppColors.primary),
            onPressed: () => context.go(Routes.mapFocus(station: s.id)),
          ),
        ],
      ),
    );
  }
}

/// Vue satellite fixe de l'emplacement de la station (Mapbox, ou Esri sans jeton).
class _LocationMap extends ConsumerWidget {
  const _LocationMap({required this.lat, required this.lon});
  final double lat;
  final double lon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final token = ref.watch(appConfigProvider).mapboxToken;
    return ExcludeSemantics(
      child: IgnorePointer(
        child: FlutterMap(
          options: MapOptions(
            initialCenter: LatLng(lat, lon),
            initialZoom: 15.5,
            interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
            backgroundColor: AppColors.waterDeep,
          ),
          children: [overflowTileLayer(mapboxToken: token, look: MapLook.satellite)],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value, this.valueColor});
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    child: Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 14),
        Expanded(child: Text(label, style: AppText.body.copyWith(fontSize: 15))),
        const SizedBox(width: 8),
        ConstrainedBox(
          // La valeur prend la place dont elle a besoin, jusqu'a la moitie de la ligne.
          constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.45),
          child: Text(value, textAlign: TextAlign.right, textWidthBasis: TextWidthBasis.longestLine, style: AppText.title.copyWith(fontSize: 15, fontWeight: FontWeight.w700, color: valueColor)),
        ),
      ],
    ),
  );
}
