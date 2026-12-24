import '../../../core/services/location_service.dart';

/// Un itineraire calcule (trace, duree, distance, grands axes empruntes).
class RoutePath {
  const RoutePath({required this.points, required this.duration, required this.distanceM, this.summary});

  final List<GeoPoint> points;
  final Duration duration;
  final double distanceM;

  /// Grands axes empruntes ("Pont HKB, Boulevard Mitterrand"), quand le service les donne.
  final String? summary;
}

/// Resultat d'une demande : le trajet sur et, s'il est different, le trajet direct qui traverse l'eau.
class RoutePlan {
  const RoutePlan({required this.safe, this.direct, required this.computedAt});

  final RoutePath safe;

  /// Trajet le plus court sans tenir compte de l'eau ; null s'il ne traverse aucune zone inondee.
  final RoutePath? direct;
  final DateTime computedAt;

  /// Temps perdu pour eviter l'eau.
  Duration get detour => direct == null ? Duration.zero : safe.duration - direct!.duration;
}

abstract interface class RouteRepository {
  /// Itineraire de [from] a [to] qui contourne les points [avoid] (centres des zones inondees).
  Future<RoutePlan> plan({required GeoPoint from, required GeoPoint to, required List<GeoPoint> avoid});
}
