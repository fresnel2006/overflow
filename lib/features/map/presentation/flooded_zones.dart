import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/severity.dart';
import '../../../core/services/location_service.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../../core/domain/commune.dart';
import '../../water_levels/domain/station.dart';
import '../../water_levels/presentation/station_providers.dart';
import '../domain/risk_zone.dart';
import 'zone_providers.dart';

/// Zone ou l'eau est montee en ce moment : sa station la plus haute est en vigilance ou en danger.
class FloodedZone {
  const FloodedZone(this.zone, this.station);
  final RiskZone zone;

  /// Station qui mesure le niveau le plus inquietant de la zone.
  final Station station;

  Severity get severity => station.severity;
}

/// Zones inondees ou sous surveillance, les plus graves d'abord (mesures en temps reel).
final floodedZonesProvider = Provider<AsyncValue<List<FloodedZone>>>((ref) {
  final zones = ref.watch(zonesProvider);
  final stations = ref.watch(stationsProvider);
  if (zones.hasError) return AsyncValue.error(zones.error!, zones.stackTrace ?? StackTrace.current);
  if (stations.hasError) return AsyncValue.error(stations.error!, stations.stackTrace ?? StackTrace.current);
  if (!zones.hasValue || !stations.hasValue) return const AsyncValue.loading();
  final byId = {for (final s in stations.value!) s.id: s};
  final out = <FloodedZone>[];
  for (final z in zones.value!) {
    final measured = z.stationIds.map((id) => byId[id]).nonNulls.toList();
    if (measured.isEmpty) continue;
    final worst = measured.reduce((a, b) => b.severity > a.severity || (b.severity == a.severity && b.levelCm > a.levelCm) ? b : a);
    if (worst.severity == Severity.normal) continue;
    out.add(FloodedZone(z, worst));
  }
  out.sort((a, b) => b.severity.index != a.severity.index ? b.severity.index - a.severity.index : b.station.levelCm.compareTo(a.station.levelCm));
  return AsyncValue.data(out);
});

/// Position de l'utilisateur, ou a defaut le centre de sa commune.
final myPositionProvider = FutureProvider.autoDispose<GeoPoint>((ref) async {
  try {
    return await ref.watch(locationServiceProvider).current();
  } on LocationException {
    final c = communeByName(ref.read(userCommuneProvider) ?? '') ?? abidjanCommunes.first;
    return GeoPoint(c.lat, c.lon);
  }
});

/// Distance a vol d'oiseau en metres.
double metersBetween(GeoPoint a, double lat, double lon) => distanceMeters(a.lat, a.lon, lat, lon);
