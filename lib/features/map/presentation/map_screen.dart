import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/config/app_config.dart';
import '../../../core/domain/commune.dart';
import '../../../core/domain/severity.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../../../core/services/geocoding_service.dart';
import '../../../core/services/location_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/map_style.dart';
import '../../../core/theme/severity_style.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/state_views.dart';
import '../../emergency/presentation/emergency_sheet.dart';
import '../../water_levels/domain/station.dart';
import '../../water_levels/presentation/station_providers.dart';
import '../domain/risk_zone.dart';
import 'zone_providers.dart';
import 'zone_sheet.dart';

/// Carte des zones a risque et des capteurs (maquette 7).
class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key, this.focusZoneId, this.focusStationId});

  /// Identifiant de zone ou nom de commune a centrer.
  final String? focusZoneId;
  final String? focusStationId;

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  static const _abidjan = LatLng(5.335, -4.005);

  final _map = MapController();
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  var _ready = false;
  var _satellite = true;
  var _locating = false;
  // Les pastilles des capteurs n'apparaissent qu'en vue rapprochee pour ne pas couvrir les zones.
  static const _stationZoom = 14.0;
  var _showStations = false;
  GeoPoint? _me;
  Place? _myPlace;
  var _resolvingPlace = false;
  String? _handledFocus;
  String? _selected;
  // Lieux Mapbox correspondant a la recherche (en plus des zones a risque).
  List<Place> _places = const [];
  String _placesQuery = '';

  @override
  void initState() {
    super.initState();
    _searchFocus.addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(MapScreen old) {
    super.didUpdateWidget(old);
    if (old.focusZoneId != widget.focusZoneId || old.focusStationId != widget.focusStationId) _handledFocus = null;
  }

  @override
  void dispose() {
    _map.dispose();
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  /// Centre la carte sur la zone ou la station demandee (lien depuis l'accueil, une alerte, une station).
  void _applyFocus(List<RiskZone> zones, List<Station> stations) {
    final key = '${widget.focusZoneId}|${widget.focusStationId}';
    if (!_ready || _handledFocus == key || (widget.focusZoneId == null && widget.focusStationId == null)) return;
    _handledFocus = key;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.focusStationId != null) {
        final s = stations.where((s) => s.id == widget.focusStationId).firstOrNull;
        if (s == null) return;
        _map.move(LatLng(s.lat, s.lon), 15);
        final zone = zones.where((z) => z.stationIds.contains(s.id)).firstOrNull;
        if (zone != null) _openZone(zone);
        return;
      }
      final f = widget.focusZoneId!;
      final zone = zones.where((z) => z.id == f).firstOrNull ?? zones.where((z) => z.commune == f).firstOrNull;
      if (zone != null) {
        _map.move(LatLng(zone.lat, zone.lon), 14.5);
        _openZone(zone);
      } else {
        final c = communeByName(f);
        if (c != null) _map.move(LatLng(c.lat, c.lon), 14);
      }
    });
  }

  Future<void> _openZone(RiskZone zone) async {
    _searchFocus.unfocus();
    // La zone est centree dans la partie visible au-dessus de la feuille, et entouree de blanc.
    final cam = _map.camera;
    final zoom = cam.zoom < 14 ? 14.5 : cam.zoom;
    final offset = 0.0026 * (1 << 14) / (1 << zoom.floor());
    _map.move(LatLng(zone.lat - offset, zone.lon), zoom);
    setState(() => _selected = zone.id);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ZoneSheet(zone: zone),
    );
    if (mounted) setState(() => _selected = null);
  }

  void _onMapTap(LatLng p, List<RiskZone> zones) {
    // La plus petite zone contenant le point (zones imbriquees).
    final hits = zones.where((z) => z.contains(p.latitude, p.longitude)).toList()..sort((a, b) => a.radiusM.compareTo(b.radiusM));
    if (hits.isNotEmpty) _openZone(hits.first);
  }

  void _zoom(double delta) {
    final cam = _map.camera;
    _map.move(cam.center, (cam.zoom + delta).clamp(3, 18));
  }

  Future<void> _locate() async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _locating = true);
    try {
      final p = await ref.read(locationServiceProvider).current();
      setState(() {
        _me = p;
        _myPlace = null;
        _resolvingPlace = true;
      });
      _map.move(LatLng(p.lat, p.lon), 16.5);
      // Adresse exacte (rue, quartier, commune) via Mapbox.
      final place = await ref.read(geocodingServiceProvider).reverse(p.lat, p.lon);
      if (mounted) setState(() => _myPlace = place);
    } on LocationException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.reason == LocationFailure.unavailable ? l.mapLocationError : l.mapLocationDenied)));
    } finally {
      if (mounted) {
        setState(() {
          _locating = false;
          _resolvingPlace = false;
        });
      }
    }
  }

  Future<void> _searchPlaces(String query) async {
    final q = query.trim();
    _placesQuery = q;
    if (q.length < 3) {
      if (_places.isNotEmpty) setState(() => _places = const []);
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 350)); // attend la fin de la frappe
    if (!mounted || q != _placesQuery) return;
    final found = await ref.read(geocodingServiceProvider).search(q);
    if (mounted && q == _placesQuery) setState(() => _places = found);
  }

  void _goToPlace(Place p) {
    _searchFocus.unfocus();
    _search.text = p.name;
    setState(() => _places = const []);
    _map.move(LatLng(p.lat, p.lon), 16);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final zones = ref.watch(zonesProvider);
    final stations = ref.watch(stationsProvider);
    final zoneList = zones.value ?? const <RiskZone>[];
    final stationList = stations.value ?? const <Station>[];
    if (zones.hasValue && stations.hasValue) _applyFocus(zoneList, stationList);
    final mapbox = ref.watch(appConfigProvider).mapboxToken;
    final communes = ref.watch(communesProvider).value ?? abidjanCommunes;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _satellite ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Stack(
        children: [
          FlutterMap(
            mapController: _map,
            options: MapOptions(
              initialCenter: _abidjan,
              initialZoom: 11.6,
              minZoom: 9,
              maxZoom: 18,
              backgroundColor: const Color(0xFFDDE6EE),
              interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
              onMapReady: () => setState(() => _ready = true),
              onTap: (_, p) => _onMapTap(p, zoneList),
              onPositionChanged: (camera, _) {
                final show = camera.zoom >= _stationZoom;
                if (show != _showStations) setState(() => _showStations = show);
              },
            ),
            children: [
              overflowTileLayer(mapboxToken: mapbox, look: _satellite ? MapLook.satellite : MapLook.light),
              CircleLayer(
                circles: [
                  if (_me?.accuracyM != null)
                    CircleMarker(
                      point: LatLng(_me!.lat, _me!.lon),
                      radius: _me!.accuracyM!,
                      useRadiusInMeter: true,
                      color: AppColors.primary.withValues(alpha: 0.12),
                      borderColor: AppColors.primary.withValues(alpha: 0.5),
                      borderStrokeWidth: 1,
                    ),
                  for (final z in zoneList)
                    CircleMarker(
                      // Disque de taille fixe sous l'epingle, lisible a tous les niveaux de zoom.
                      point: LatLng(z.lat, z.lon),
                      radius: z.id == _selected ? 26 : 22,
                      color: z.risk.color.withValues(alpha: z.id == _selected ? 0.55 : 0.45),
                      borderColor: Colors.white.withValues(alpha: 0.9),
                      borderStrokeWidth: z.id == _selected ? 4 : 2,
                    ),
                ],
              ),
              if (!_showStations)
                MarkerLayer(
                  markers: [
                    for (final c in communes)
                      Marker(point: LatLng(c.lat, c.lon), width: 140, height: 26, alignment: const Alignment(0, 2.2), child: _CommuneLabel(c.name)),
                  ],
                ),
              MarkerLayer(
                markers: [
                  if (_showStations)
                    for (final s in stationList)
                      Marker(
                        point: LatLng(s.lat, s.lon),
                        width: 30,
                        height: 30,
                        child: _StationDot(station: s, onTap: () => context.push(Routes.station(s.id))),
                      ),
                  for (final z in zoneList)
                    Marker(
                      // En vue rapprochee, le pin est decale pour laisser voir le capteur au centre.
                      point: _showStations ? LatLng(z.lat + 0.0012, z.lon) : LatLng(z.lat, z.lon),
                      width: 44,
                      height: 50,
                      alignment: Alignment.topCenter,
                      child: _ZonePin(color: z.risk.color, label: z.name, onTap: () => _openZone(z)),
                    ),
                  if (_me != null) Marker(point: LatLng(_me!.lat, _me!.lon), width: 22, height: 22, child: const _MeDot()),
                ],
              ),
            ],
          ),

          // Recherche + controles.
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SearchBar(
                    controller: _search,
                    focusNode: _searchFocus,
                    onChanged: (q) {
                      setState(() {});
                      _searchPlaces(q);
                    },
                  ),
                  if (_searchFocus.hasFocus && _search.text.trim().isNotEmpty)
                    _SearchResults(
                      zones: zoneList.where((z) => matchesQuery('${z.name} ${z.commune}', _search.text.trim())).take(4).toList(),
                      places: _places,
                      onSelectPlace: _goToPlace,
                      onSelect: (z) {
                        _search.text = z.name;
                        _map.move(LatLng(z.lat, z.lon), 14.5);
                        _openZone(z);
                      },
                    ),
                  if (_me != null && !_searchFocus.hasFocus) ...[
                    const SizedBox(height: 10),
                    _MyPositionCard(
                      point: _me!,
                      place: _myPlace,
                      loading: _resolvingPlace,
                      onTap: () => _map.move(LatLng(_me!.lat, _me!.lon), 17),
                      onClose: () => setState(() {
                        _me = null;
                        _myPlace = null;
                      }),
                    ),
                  ],
                  if (!_searchFocus.hasFocus) ...[
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: _MapPill(
                            icon: LucideIcons.waves,
                            label: l.floodedStreetsTitle,
                            onTap: () => context.push(Routes.floodedStreets),
                          ),
                        ),
                        const SizedBox(width: 10),
                        _MapPill(icon: LucideIcons.siren, label: l.mapEmergency, danger: true, onTap: () => showEmergencySheet(context)),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Zoom, position et fond de carte, en bas a gauche au-dessus de la legende.
          Positioned(
            left: 16,
            bottom: 128,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), boxShadow: AppShadows.floating),
                  child: Column(
                    children: [
                      _RoundAction(icon: LucideIcons.plus, tooltip: l.mapZoomIn, onTap: () => _zoom(1)),
                      Container(width: 24, height: 1, color: AppColors.divider),
                      _RoundAction(icon: LucideIcons.minus, tooltip: l.mapZoomOut, onTap: () => _zoom(-1)),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                _RoundAction(icon: LucideIcons.locateFixed, tooltip: l.mapMyPosition, color: AppColors.primary, loading: _locating, floating: true, onTap: _locate),
                const SizedBox(height: 10),
                _RoundAction(icon: LucideIcons.layers, tooltip: _satellite ? l.mapPlan : l.mapSatellite, floating: true, onTap: () => setState(() => _satellite = !_satellite)),
              ],
            ),
          ),

          // Etats de chargement et d'erreur des zones.
          if (zones.isLoading && !zones.hasValue) const Positioned(top: 0, bottom: 0, left: 0, right: 0, child: IgnorePointer(child: LoadingView())),
          if (zones.hasError && !zones.hasValue)
            Positioned(
              left: 16,
              right: 16,
              top: 140,
              child: Material(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                child: ErrorView(error: zones.error!, compact: true, onRetry: () => ref.invalidate(zonesProvider)),
              ),
            ),

          Positioned(
            left: 16,
            right: 16,
            bottom: 14,
            child: _LegendCard(updatedAt: stationList.isEmpty ? null : stationList.first.updatedAt, attribution: mapAttribution(mapbox)),
          ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.controller, required this.focusNode, required this.onChanged});
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    const none = OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(52)), borderSide: BorderSide.none);
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(52), boxShadow: AppShadows.floating),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        style: AppText.body.copyWith(fontSize: 14.5),
        decoration: InputDecoration(
          hintText: context.l10n.mapSearchHint,
          hintStyle: AppText.body.copyWith(fontSize: 14.5, color: AppColors.textSecondary),
          prefixIcon: const Padding(padding: EdgeInsets.only(left: 18, right: 12), child: Icon(LucideIcons.search, size: 20, color: AppColors.textSecondary)),
          prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
                  tooltip: context.l10n.commonClose,
                  icon: const Icon(LucideIcons.x, size: 18),
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                    focusNode.unfocus();
                  },
                ),
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
          border: none,
          enabledBorder: none,
          focusedBorder: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(52)), borderSide: BorderSide(color: AppColors.primary)),
        ),
      ),
    );
  }
}

/// Pilule flottante sur la carte : "Rues inondees" (blanche) et "Urgence" (rouge).
class _MapPill extends StatelessWidget {
  const _MapPill({required this.icon, required this.label, required this.onTap, this.danger = false});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final fg = danger ? Colors.white : AppColors.textPrimary;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(48),
        color: danger ? null : AppColors.surface,
        gradient: danger ? const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: AppColors.dangerButton) : null,
        boxShadow: AppShadows.floating,
      ),
      child: Material(
        type: MaterialType.transparency,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: EdgeInsets.fromLTRB(danger ? 15 : 14, 8, danger ? 18 : 17, 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 20, color: danger ? Colors.white : AppColors.primary),
                  const SizedBox(width: 8),
                  Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.title.copyWith(fontSize: danger ? 14.5 : 14, fontWeight: danger ? FontWeight.w700 : FontWeight.w600, color: fg))),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bouton rond de 48 (zoom, position, fond de carte).
class _RoundAction extends StatelessWidget {
  const _RoundAction({required this.icon, required this.tooltip, required this.onTap, this.color = AppColors.textPrimary, this.loading = false, this.floating = false});
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color color;
  final bool loading;
  final bool floating;

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: floating ? AppColors.surface : Colors.transparent,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: loading ? null : onTap,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: loading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : Icon(icon, size: 21, color: color),
          ),
        ),
      ),
    );
    return Tooltip(
      message: tooltip,
      child: floating ? DecoratedBox(decoration: const BoxDecoration(shape: BoxShape.circle, boxShadow: AppShadows.floating), child: button) : button,
    );
  }
}

/// Nom d'une commune, blanc cerne de bleu nuit pour rester lisible sur la photo satellite.
class _CommuneLabel extends StatelessWidget {
  const _CommuneLabel(this.name);
  final String name;

  @override
  Widget build(BuildContext context) {
    final style = AppText.title.copyWith(fontSize: 13.5, fontWeight: FontWeight.w700, height: 1.2);
    return IgnorePointer(
      child: MediaQuery.withNoTextScaling(
        child: Center(
          child: Stack(
            children: [
              Text(
                name,
                maxLines: 1,
                style: style.copyWith(
                  foreground: Paint()
                    ..style = PaintingStyle.stroke
                    ..strokeWidth = 3
                    ..strokeJoin = StrokeJoin.round
                    ..color = AppColors.waterDeep,
                ),
              ),
              Text(name, maxLines: 1, style: style.copyWith(color: Colors.white)),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchResults extends StatelessWidget {
  const _SearchResults({required this.zones, required this.onSelect, this.places = const [], this.onSelectPlace});
  final List<RiskZone> zones;
  final ValueChanged<RiskZone> onSelect;
  final List<Place> places;
  final ValueChanged<Place>? onSelectPlace;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 8),
    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppRadius.lg), boxShadow: AppShadows.card),
    child: zones.isEmpty && places.isEmpty
        ? Padding(
            padding: const EdgeInsets.all(16),
            child: Text(context.l10n.mapNoResult, style: AppText.bodyMuted),
          )
        : Column(
            children: [
              for (final z in zones)
                ListTile(
                  dense: true,
                  leading: Icon(LucideIcons.mapPin, color: z.risk.color, size: 20),
                  title: Text(z.name, style: AppText.title.copyWith(fontSize: 13.5)),
                  subtitle: Text(z.risk.label(context.l10n), style: AppText.caption),
                  onTap: () => onSelect(z),
                ),
              for (final p in places)
                ListTile(
                  dense: true,
                  leading: const Icon(LucideIcons.mapPinned, color: AppColors.primary, size: 20),
                  title: Text(p.name, style: AppText.title.copyWith(fontSize: 13.5)),
                  subtitle: Text(p.address, style: AppText.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                  onTap: () => onSelectPlace?.call(p),
                ),
            ],
          ),
  );
}

class _ZonePin extends StatelessWidget {
  const _ZonePin({required this.color, required this.label, required this.onTap});
  final Color color;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: CustomPaint(size: const Size(44, 50), painter: _PinPainter(color)),
    ),
  );
}

/// Epingle coloree, cernee de blanc, avec un point blanc au centre.
class _PinPainter extends CustomPainter {
  const _PinPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final r = w * 0.36;
    final c = Offset(w / 2, r + 3);
    final tip = Offset(w / 2, size.height - 2);
    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..cubicTo(c.dx - r * 0.55, tip.dy - r * 0.9, c.dx - r, c.dy + r * 0.75, c.dx - r, c.dy)
      ..arcToPoint(Offset(c.dx + r, c.dy), radius: Radius.circular(r))
      ..cubicTo(c.dx + r, c.dy + r * 0.75, c.dx + r * 0.55, tip.dy - r * 0.9, tip.dx, tip.dy)
      ..close();
    canvas.drawShadow(path, const Color(0xFF081E3C), 3, false);
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = Colors.white,
    );
    canvas.drawCircle(c, r * 0.38, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_PinPainter old) => old.color != color;
}

class _StationDot extends StatelessWidget {
  const _StationDot({required this.station, required this.onTap});
  final Station station;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '${station.name} ${Fmt.cm(station.levelCm)}',
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: station.severity.color, width: 2.5),
          boxShadow: AppShadows.soft,
        ),
        child: Icon(LucideIcons.droplet, size: 14, color: station.severity == Severity.normal ? AppColors.primary : station.severity.color),
      ),
    ),
  );
}

class _MeDot extends StatelessWidget {
  const _MeDot();

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppColors.primary,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 3),
      boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.4), blurRadius: 10, spreadRadius: 4)],
    ),
  );
}

class _LegendCard extends StatelessWidget {
  const _LegendCard({required this.updatedAt, required this.attribution});
  final DateTime? updatedAt;
  final String attribution;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 13, 18, 11),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppRadius.lg), boxShadow: AppShadows.floating),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(child: Text(l.mapLegend, style: AppText.title.copyWith(fontSize: 14.5))),
              const SizedBox(width: 8),
              Text(l.commonUpdatedAt(Fmt.time(updatedAt ?? DateTime.now())), style: AppText.caption.copyWith(fontSize: 12)),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 18,
            runSpacing: 6,
            children: [
              for (final r in [RiskLevel.high, RiskLevel.medium, RiskLevel.low])
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 11, height: 11, decoration: BoxDecoration(color: r.color, shape: BoxShape.circle)),
                    const SizedBox(width: 6),
                    Text(r.legend(l), style: AppText.caption.copyWith(fontSize: 12.5, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 7),
          Text(attribution, style: AppText.caption.copyWith(fontSize: 10.5)),
        ],
      ),
    );
  }
}

extension on RiskLevel {
  /// "Risque eleve", "Moyen", "Faible" : la legende reste courte.
  String legend(AppLocalizations l) => switch (this) {
    RiskLevel.high => l.riskHigh,
    RiskLevel.medium => l.mapLegendMedium,
    RiskLevel.low => l.mapLegendLow,
  };
}

/// "Vous etes ici" : adresse exacte (Mapbox) et precision du GPS.
class _MyPositionCard extends StatelessWidget {
  const _MyPositionCard({required this.point, required this.place, required this.loading, required this.onTap, required this.onClose});
  final GeoPoint point;
  final Place? place;
  final bool loading;
  final VoidCallback onTap;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final coords = '${point.lat.toStringAsFixed(5)}, ${point.lon.toStringAsFixed(5)}';
    final accuracy = point.accuracyM == null ? null : l.mapAccuracy(point.accuracyM!.round());
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppRadius.lg), boxShadow: AppShadows.card),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), shape: BoxShape.circle),
                  child: const Icon(LucideIcons.navigation, size: 18, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.mapYouAreHere, style: AppText.caption.copyWith(fontSize: 11)),
                      if (loading)
                        Text(l.mapFindingAddress, style: AppText.title.copyWith(fontSize: 13.5, color: AppColors.textSecondary))
                      else
                        Text(place?.address ?? coords, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.title.copyWith(fontSize: 13.5)),
                      Text([if (place != null) coords, ?accuracy].join(' · '), style: AppText.caption.copyWith(fontSize: 10.5)),
                    ],
                  ),
                ),
                IconButton(tooltip: l.commonClose, onPressed: onClose, icon: const Icon(LucideIcons.x, size: 18)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
