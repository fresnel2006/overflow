import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/services/location_service.dart';
import '../../../core/storage/preferences.dart';
import '../../map/presentation/flooded_zones.dart';
import '../../map/presentation/zone_providers.dart';
import '../../shelters/data/shelter_repositories.dart';
import '../../shelters/domain/shelter.dart';
import '../data/route_repositories.dart';
import '../data/trip_repository.dart';
import '../domain/safe_route.dart';
import '../domain/saved_trip.dart';

final routeRepositoryProvider = Provider<RouteRepository>((ref) {
  final c = ref.watch(appConfigProvider);
  return c.hasMapbox ? MapboxRouteRepository(c.mapboxToken) : MockRouteRepository();
});

final shelterRepositoryProvider = Provider<ShelterRepository>((ref) {
  if (ref.watch(appConfigProvider).useMocks) return MockShelterRepository();
  return ApiShelterRepository(ref.watch(apiClientProvider));
});

/// Lieux surs du plus proche au plus loin, avec leur distance en metres.
final nearbySheltersProvider = FutureProvider.autoDispose<List<(Shelter, double)>>((ref) async {
  final me = await ref.watch(myPositionProvider.future);
  final list = await ref.watch(shelterRepositoryProvider).fetchShelters(lat: me.lat, lon: me.lon);
  final withDistance = [for (final s in list) (s, metersBetween(me, s.lat, s.lon))]..sort((a, b) => a.$2.compareTo(b.$2));
  return withDistance;
});

/// Demande d'itineraire : depart, arrivee et zone a eviter en plus des zones inondees.
typedef RouteQuery = ({NamedPoint from, NamedPoint to, String? avoidZoneId});

/// Itineraire qui contourne les zones ou l'eau est montee en ce moment.
final safeRouteProvider = FutureProvider.autoDispose.family<RoutePlan, RouteQuery>((ref, q) async {
  // Recalcule seulement quand la liste des zones inondees change, pas a chaque mesure.
  ref.watch(floodedZonesProvider.select((v) => (v.value ?? const <FloodedZone>[]).map((f) => f.zone.id).join(',')));
  final flooded = ref.read(floodedZonesProvider).value ?? const <FloodedZone>[];
  final avoid = <GeoPoint>[for (final f in flooded) GeoPoint(f.zone.lat, f.zone.lon)];
  if (q.avoidZoneId != null) {
    final forced = flooded.where((f) => f.zone.id == q.avoidZoneId).firstOrNull;
    if (forced == null) {
      final zones = ref.read(zonesProvider).value ?? const [];
      final z = zones.where((z) => z.id == q.avoidZoneId).firstOrNull;
      if (z != null) avoid.add(GeoPoint(z.lat, z.lon));
    }
  }
  return ref.watch(routeRepositoryProvider).plan(from: q.from.point, to: q.to.point, avoid: avoid);
});

final tripRepositoryProvider = Provider<TripRepository>((ref) => LocalTripRepository(ref.watch(sharedPreferencesProvider)));

class SavedTripsNotifier extends Notifier<List<SavedTrip>> {
  @override
  List<SavedTrip> build() => ref.watch(tripRepositoryProvider).load();

  void _set(List<SavedTrip> next) {
    state = next;
    ref.read(tripRepositoryProvider).save(next);
  }

  /// Ajoute le trajet (sauf s'il existe deja) ; renvoie false s'il etait deja enregistre.
  bool add(NamedPoint from, NamedPoint to) {
    final exists = state.any((t) => t.from.name == from.name && t.to.name == to.name);
    if (exists) return false;
    _set([...state, SavedTrip(id: DateTime.now().microsecondsSinceEpoch.toString(), from: from, to: to, savedAt: DateTime.now())]);
    return true;
  }

  void remove(String id) => _set([for (final t in state) if (t.id != id) t]);
}

final savedTripsProvider = NotifierProvider<SavedTripsNotifier, List<SavedTrip>>(SavedTripsNotifier.new);
