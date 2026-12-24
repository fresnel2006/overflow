import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/app_config.dart';
import '../../../core/domain/commune.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../../../core/services/location_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/map_style.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/badges.dart';
import '../../../core/widgets/buttons.dart';
import '../../map/presentation/flooded_zones.dart';
import '../../map/presentation/map_markers.dart';
import '../domain/safe_route.dart';
import '../domain/saved_trip.dart';
import 'place_picker.dart';
import 'route_providers.dart';

/// Trajet sur (maquette 15) : itineraire qui contourne les zones inondees en ce moment.
class SafeRouteScreen extends ConsumerStatefulWidget {
  const SafeRouteScreen({super.key, this.from, this.to, this.avoidZoneId});

  final NamedPoint? from;
  final NamedPoint? to;

  /// Zone a eviter en plus des zones inondees (lien "Eviter cette zone" de la carte).
  final String? avoidZoneId;

  @override
  ConsumerState<SafeRouteScreen> createState() => _SafeRouteScreenState();
}

class _SafeRouteScreenState extends ConsumerState<SafeRouteScreen> {
  final _map = MapController();
  late NamedPoint? _from = widget.from;
  late NamedPoint? _to = widget.to;
  var _locating = false;
  String? _fitted;

  @override
  void initState() {
    super.initState();
    if (_from == null) WidgetsBinding.instance.addPostFrameCallback((_) => _locate());
  }

  Future<void> _locate() async {
    final l = context.l10n;
    setState(() => _locating = true);
    try {
      final here = await currentNamedPoint(ref, l.routeMyPosition);
      if (mounted) setState(() => _from = here);
    } on LocationException {
      // Sans GPS, on part du centre de la commune suivie.
      final me = await ref.read(myPositionProvider.future);
      if (mounted) setState(() => _from = NamedPoint(l.routeMyPosition, me));
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _change({required bool start}) async {
    final l = context.l10n;
    final picked = await showPlacePicker(context, title: start ? l.routeFrom : l.routeTo);
    if (picked == null || !mounted) return;
    setState(() => start ? _from = picked : _to = picked);
  }

  void _fit(RoutePlan plan) {
    final key = '${plan.safe.points.length}-${plan.computedAt.millisecondsSinceEpoch}';
    if (_fitted == key) return;
    _fitted = key;
    final pts = [...plan.safe.points, ...?plan.direct?.points].map((p) => LatLng(p.lat, p.lon)).toList();
    if (pts.length < 2) return;
    final top = MediaQuery.paddingOf(context).top;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _map.fitCamera(CameraFit.coordinates(coordinates: pts, padding: EdgeInsets.fromLTRB(40, top + 80, 40, 470)));
    });
  }

  /// Ouvre la navigation du telephone en passant par des points du trajet sur.
  Future<void> _start(RoutePlan plan) async {
    final l = context.l10n;
    final pts = plan.safe.points;
    final via = pts.length < 6 ? const <GeoPoint>[] : [for (var i = 1; i <= 3; i++) pts[pts.length * i ~/ 4]];
    final uri = Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'origin': '${_from!.point.lat},${_from!.point.lon}',
      'destination': '${_to!.point.lat},${_to!.point.lon}',
      'travelmode': 'driving',
      if (via.isNotEmpty) 'waypoints': via.map((p) => '${p.lat},${p.lon}').join('|'),
    });
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication).catchError((_) => false);
    if (!ok && mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.routeOpenError)));
  }

  void _save() {
    final l = context.l10n;
    final added = ref.read(savedTripsProvider.notifier).add(_from!, _to!);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(added ? l.routeSaved : l.routeAlreadySaved),
          action: SnackBarAction(label: l.myTripsTitle, onPressed: () => context.push(Routes.myTrips)),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final token = ref.watch(appConfigProvider).mapboxToken;
    final flooded = ref.watch(floodedZonesProvider).value ?? const <FloodedZone>[];
    final from = _from, to = _to;
    final plan = from != null && to != null ? ref.watch(safeRouteProvider((from: from, to: to, avoidZoneId: widget.avoidZoneId))) : null;
    final value = plan?.value;
    if (value != null) _fit(value);
    final center = from?.point ?? GeoPoint(abidjanCommunes.first.lat, abidjanCommunes.first.lon);

    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _map,
            options: MapOptions(initialCenter: LatLng(center.lat, center.lon), initialZoom: 12.5, interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate)),
            children: [
              overflowTileLayer(mapboxToken: token, look: MapLook.light),
              if (value != null)
                PolylineLayer(
                  polylines: [
                    if (value.direct != null)
                      Polyline(points: _latLngs(value.direct!.points), color: AppColors.danger, strokeWidth: 4, pattern: const StrokePattern.dotted(spacingFactor: 2)),
                    Polyline(points: _latLngs(value.safe.points), color: Colors.white, strokeWidth: 10),
                    Polyline(points: _latLngs(value.safe.points), color: AppColors.primary, strokeWidth: 6),
                  ],
                ),
              MarkerLayer(
                markers: [
                  for (final f in flooded)
                    Marker(point: LatLng(f.zone.lat, f.zone.lon), width: 90, height: 46, child: LevelTag(label: Fmt.cm(f.station.levelCm), severity: f.severity)),
                  if (from != null) Marker(point: LatLng(from.point.lat, from.point.lon), width: 20, height: 20, child: const _StartDot()),
                  if (to != null)
                    Marker(point: LatLng(to.point.lat, to.point.lon), width: 44, height: 50, alignment: Alignment.topCenter, child: const CustomPaint(painter: MapPinPainter(AppColors.primary))),
                ],
              ),
            ],
          ),
          Positioned(
            left: 20,
            top: MediaQuery.paddingOf(context).top + 22,
            child: CircleIconButton(
              icon: LucideIcons.arrowLeft,
              size: 46,
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: () => context.canPop() ? context.pop() : context.go(Routes.home),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: _RouteSheet(
              attribution: mapAttribution(token),
              child: switch ((from, to, plan)) {
                (null, _, _) => _Waiting(label: _locating ? l.routeLocating : l.routeMyPosition),
                (_, null, _) => _PickDestination(from: from!, onChangeFrom: () => _change(start: true), onPickTo: () => _change(start: false)),
                (_, _, AsyncValue(:final error?)) => _RouteError(error: error, onRetry: () => ref.invalidate(safeRouteProvider)),
                (_, _, AsyncValue(hasValue: true, :final value)) => _RouteDetails(
                  plan: value!,
                  from: from!,
                  to: to!,
                  flooded: flooded,
                  onChangeFrom: () => _change(start: true),
                  onChangeTo: () => _change(start: false),
                  onStart: () => _start(value),
                  onSave: _save,
                ),
                _ => _Waiting(label: l.routeComputing),
              },
            ),
          ),
        ],
      ),
    );
  }

  static List<LatLng> _latLngs(List<GeoPoint> pts) => [for (final p in pts) LatLng(p.lat, p.lon)];
}

/// Feuille blanche du bas, avec sa poignee.
class _RouteSheet extends StatelessWidget {
  const _RouteSheet({required this.child, required this.attribution});
  final Widget child;
  final String attribution;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(0, 0, 12, 6),
        child: Text(attribution, style: AppText.caption.copyWith(fontSize: 10, color: AppColors.textSecondary)),
      ),
      ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.72),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            boxShadow: [BoxShadow(color: Color(0x73081E3C), offset: Offset(0, -16), blurRadius: 40, spreadRadius: -12)],
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 22 + MediaQuery.paddingOf(context).bottom),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 30,
                  child: Center(child: Container(width: 40, height: 5, decoration: BoxDecoration(color: const Color(0xFFD5E1EE), borderRadius: BorderRadius.circular(3)))),
                ),
                child,
              ],
            ),
          ),
        ),
      ),
    ],
  );
}

class _RouteDetails extends StatelessWidget {
  const _RouteDetails({
    required this.plan,
    required this.from,
    required this.to,
    required this.flooded,
    required this.onChangeFrom,
    required this.onChangeTo,
    required this.onStart,
    required this.onSave,
  });

  final RoutePlan plan;
  final NamedPoint from;
  final NamedPoint to;
  final List<FloodedZone> flooded;
  final VoidCallback onChangeFrom;
  final VoidCallback onChangeTo;
  final VoidCallback onStart;
  final VoidCallback onSave;

  /// Zones inondees traversees par un trajet.
  static List<FloodedZone> _crossed(List<GeoPoint> path, List<FloodedZone> zones) => [
    for (final f in zones)
      if (path.any((p) => distanceMeters(p.lat, p.lon, f.zone.lat, f.zone.lon) <= f.zone.radiusM + 150)) f,
  ];

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final safe = plan.safe;
    final stillWet = _crossed(safe.points, flooded);
    final avoided = plan.direct == null ? const <FloodedZone>[] : [for (final f in _crossed(plan.direct!.points, flooded)) if (!stillWet.contains(f)) f];
    final minutes = safe.duration.inMinutes.clamp(1, 9999);
    final km = (safe.distanceM / 1000).toStringAsFixed(safe.distanceM < 10000 ? 1 : 0).replaceAll('.', ',');
    final detour = plan.detour.inMinutes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: stillWet.isEmpty
              ? StatusPill(label: l.routeNoFlood, color: const Color(0xFF12803B), background: const Color(0xFFDDF7E6), dot: AppColors.success)
              : StatusPill(label: l.routeNearFlood, color: AppColors.warningText, background: AppColors.warningSoft, dot: AppColors.warning),
        ),
        const SizedBox(height: 8),
        Text(safe.summary == null ? l.routeTitleTo(to.name) : l.routeTitleVia(safe.summary!), style: AppText.h2.copyWith(fontSize: 24, height: 1.25)),
        Text(l.routeFacts(minutes, km, Fmt.time(plan.computedAt)), style: AppText.bodyMuted.copyWith(fontSize: 13.5)),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 3),
          decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(20)),
          child: Column(
            children: [
              _EndRow(label: l.routeFrom, name: from.name, filled: false, onChange: onChangeFrom),
              const CardDivider(),
              _EndRow(label: l.routeTo, name: to.name, filled: true, onChange: onChangeTo),
            ],
          ),
        ),
        if (avoided.isNotEmpty) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              IconTile.circle(icon: LucideIcons.triangleAlert, color: AppColors.warningText, background: const Color(0xFFFEF1CF), size: 46, iconSize: 21),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.routeAvoided(avoided.first.zone.name), style: AppText.title.copyWith(fontSize: 15)),
                    Text(
                      '${l.routeLevelTrend(Fmt.cm(avoided.first.station.levelCm), avoided.first.station.trend.name)} ${detour > 0 ? l.routeDetour(detour) : ''}'.trim(),
                      style: AppText.bodyMuted.copyWith(fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        PrimaryButton(label: l.routeStart, icon: LucideIcons.navigation, onPressed: onStart),
        const SizedBox(height: 4),
        TextButton.icon(
          onPressed: onSave,
          style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          icon: const Icon(LucideIcons.bellPlus, size: 18, color: AppColors.primary),
          label: Text(l.routeSave, style: AppText.title.copyWith(fontSize: 14, color: AppColors.primary)),
        ),
      ],
    );
  }
}

class _EndRow extends StatelessWidget {
  const _EndRow({required this.label, required this.name, required this.filled, required this.onChange});
  final String label;
  final String name;
  final bool filled;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 6, 6, 6),
    child: Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(color: filled ? AppColors.primary : AppColors.surface, shape: BoxShape.circle, border: Border.all(color: AppColors.primary, width: 4)),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppText.bodyMuted.copyWith(fontSize: 12)),
              Text(name, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.title.copyWith(fontSize: 15)),
            ],
          ),
        ),
        TextLinkButton(label: context.l10n.routeChange, onPressed: onChange, fontSize: 13.5),
      ],
    ),
  );
}

class _PickDestination extends StatelessWidget {
  const _PickDestination({required this.from, required this.onChangeFrom, required this.onPickTo});
  final NamedPoint from;
  final VoidCallback onChangeFrom;
  final VoidCallback onPickTo;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.routeWhereTo, style: AppText.h2.copyWith(fontSize: 24)),
        Text(l.routeWhereToHint, style: AppText.bodyMuted.copyWith(fontSize: 13.5)),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 3),
          decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(20)),
          child: _EndRow(label: l.routeFrom, name: from.name, filled: false, onChange: onChangeFrom),
        ),
        const SizedBox(height: 16),
        PrimaryButton(label: l.routePickTo, icon: LucideIcons.search, onPressed: onPickTo),
      ],
    );
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 28),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5)),
        const SizedBox(width: 14),
        Flexible(child: Text(label, style: AppText.bodyMuted)),
      ],
    ),
  );
}

class _RouteError extends StatelessWidget {
  const _RouteError({required this.error, required this.onRetry});
  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final message = error is NotFoundException ? l.routeNotFound : (error is AppException ? describeError(l, error as AppException).message : l.errorGenericTitle);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(message, textAlign: TextAlign.center, style: AppText.body),
        const SizedBox(height: 14),
        OutlinePillButton(label: l.commonRetry, onPressed: onRetry),
      ],
    );
  }
}

/// Point de depart : rond blanc cerne de bleu.
class _StartDot extends StatelessWidget {
  const _StartDot();

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppColors.surface,
      shape: BoxShape.circle,
      border: Border.all(color: AppColors.primary, width: 5),
      boxShadow: const [BoxShadow(color: Color(0x40081E3C), blurRadius: 6)],
    ),
  );
}

/// Lecture d'un point "lat,lon" passe dans l'adresse de la page.
NamedPoint? parseNamedPoint(String? coords, String? name) {
  if (coords == null) return null;
  final parts = coords.split(',');
  if (parts.length != 2) return null;
  final lat = double.tryParse(parts[0]), lon = double.tryParse(parts[1]);
  if (lat == null || lon == null) return null;
  return NamedPoint(name ?? coords, GeoPoint(lat, lon));
}
