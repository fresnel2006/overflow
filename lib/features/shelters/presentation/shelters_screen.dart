import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/config/app_config.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/map_style.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/state_views.dart';
import '../../map/presentation/flooded_zones.dart';
import '../../map/presentation/map_markers.dart';
import '../../safe_route/presentation/route_providers.dart';
import '../domain/shelter.dart';

/// Lieux surs autour de vous (maquette 16) : points hauts ou attendre que l'eau baisse.
class SheltersScreen extends ConsumerWidget {
  const SheltersScreen({super.key});

  /// Marche a pied : environ 75 metres par minute.
  static int walkMinutes(double meters) => (meters / 75).ceil().clamp(1, 999);

  static String distanceLabel(double m) => m < 1000 ? '${(m / 10).round() * 10} m' : '${(m / 1000).toStringAsFixed(1).replaceAll('.', ',')} km';

  void _goTo(BuildContext context, Shelter s) => context.push(Routes.safeRouteTo(lat: s.lat, lon: s.lon, name: s.name));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final token = ref.watch(appConfigProvider).mapboxToken;
    final me = ref.watch(myPositionProvider).value;
    final shelters = ref.watch(nearbySheltersProvider);
    final flooded = ref.watch(floodedZonesProvider).value ?? const <FloodedZone>[];
    final nearest = (shelters.value ?? const []).take(3).toList();
    final top = MediaQuery.paddingOf(context).top;

    return Scaffold(
      body: Stack(
        children: [
          if (me != null)
            FlutterMap(
              options: MapOptions(
                initialCameraFit: nearest.isEmpty
                    ? null
                    : CameraFit.coordinates(
                        coordinates: [LatLng(me.lat, me.lon), for (final (s, _) in nearest) LatLng(s.lat, s.lon)],
                        padding: EdgeInsets.fromLTRB(50, top + 90, 50, 480),
                        maxZoom: 15.5,
                      ),
                initialCenter: LatLng(me.lat, me.lon),
                initialZoom: 14,
                interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
              ),
              children: [
                overflowTileLayer(mapboxToken: token, look: MapLook.light),
                MarkerLayer(
                  markers: [
                    for (final f in flooded)
                      Marker(point: LatLng(f.zone.lat, f.zone.lon), width: 90, height: 46, child: LevelTag(label: Fmt.cm(f.station.levelCm), severity: f.severity)),
                    for (final (i, (s, _)) in nearest.indexed)
                      Marker(point: LatLng(s.lat, s.lon), width: 48, height: 48, child: _NumberPin(number: i + 1, label: s.name, onTap: () => _goTo(context, s))),
                    Marker(point: LatLng(me.lat, me.lon), width: 22, height: 22, child: const MyLocationDot()),
                  ],
                ),
              ],
            )
          else
            const ColoredBox(color: AppColors.surfaceMuted, child: SizedBox.expand()),
          Positioned(
            left: 20,
            top: top + 22,
            child: CircleIconButton(
              icon: LucideIcons.arrowLeft,
              size: 46,
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: () => context.canPop() ? context.pop() : context.go(Routes.home),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(0, 0, 12, 6),
                  child: Text(mapAttribution(token), style: AppText.caption.copyWith(fontSize: 10, color: AppColors.textSecondary)),
                ),
                DecoratedBox(
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                    boxShadow: [BoxShadow(color: Color(0x73081E3C), offset: Offset(0, -16), blurRadius: 40, spreadRadius: -12)],
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(20, 0, 20, 22 + MediaQuery.paddingOf(context).bottom),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            height: 30,
                            child: Center(child: Container(width: 40, height: 5, decoration: BoxDecoration(color: const Color(0xFFD5E1EE), borderRadius: BorderRadius.circular(3)))),
                          ),
                          Text(l.sheltersNearYou, style: AppText.h2.copyWith(fontSize: 23, height: 1.25)),
                          Text(l.sheltersSubtitle, style: AppText.bodyMuted.copyWith(fontSize: 13.5)),
                          const SizedBox(height: 8),
                          switch (shelters) {
                            AsyncValue(hasValue: true, :final value) when value!.isEmpty => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              child: Text(l.sheltersEmpty, textAlign: TextAlign.center, style: AppText.bodyMuted),
                            ),
                            AsyncValue(hasValue: true) => Column(
                              children: [
                                for (final (i, (s, d)) in nearest.indexed) ...[
                                  if (i > 0) const CardDivider(indent: 0),
                                  _ShelterRow(number: i + 1, shelter: s, distance: d, onTap: () => _goTo(context, s)),
                                ],
                              ],
                            ),
                            AsyncValue(:final error?) => ErrorView(error: error, compact: true, onRetry: () => ref.invalidate(nearbySheltersProvider)),
                            _ => const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
                          },
                          const SizedBox(height: 12),
                          PrimaryButton(label: l.sheltersGoNearest, icon: LucideIcons.navigation, onPressed: nearest.isEmpty ? null : () => _goTo(context, nearest.first.$1)),
                          const SizedBox(height: 10),
                          OutlinePillButton(
                            label: l.sheltersImSafe,
                            leading: const Icon(LucideIcons.users, size: 18, color: AppColors.primary),
                            onPressed: () => context.push(Routes.family),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ShelterRow extends StatelessWidget {
  const _ShelterRow({required this.number, required this.shelter, required this.distance, required this.onTap});
  final int number;
  final Shelter shelter;
  final double distance;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            _NumberBadge(number: number, size: 34),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(shelter.name, style: AppText.title.copyWith(fontSize: 15.5)),
                  Text(l.sheltersWalk(SheltersScreen.distanceLabel(distance), SheltersScreen.walkMinutes(distance)), style: AppText.body.copyWith(fontSize: 13)),
                  if (shelter.details != null) Text(shelter.details!, style: AppText.bodyMuted.copyWith(fontSize: 12.5)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(LucideIcons.chevronRight, size: 20, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _NumberBadge extends StatelessWidget {
  const _NumberBadge({required this.number, required this.size, this.border = false});
  final int number;
  final double size;
  final bool border;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: AppColors.success,
      shape: BoxShape.circle,
      border: border ? Border.all(color: Colors.white, width: 3) : null,
      boxShadow: border ? const [BoxShadow(color: Color(0x40081E3C), blurRadius: 8, offset: Offset(0, 3))] : null,
    ),
    child: Text('$number', style: AppText.title.copyWith(color: Colors.white, fontSize: size * 0.42, fontWeight: FontWeight.w700, height: 1)),
  );
}

class _NumberPin extends StatelessWidget {
  const _NumberPin({required this.number, required this.label, required this.onTap});
  final int number;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: GestureDetector(onTap: onTap, child: _NumberBadge(number: number, size: 40, border: true)),
  );
}
