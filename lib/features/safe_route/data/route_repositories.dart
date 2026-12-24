import 'dart:math' as math;

import 'package:dio/dio.dart';

import '../../../core/domain/commune.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/services/location_service.dart';
import '../domain/safe_route.dart';

/// Itineraires routiers Mapbox : les zones inondees sont exclues du calcul (exclusion de points).
class MapboxRouteRepository implements RouteRepository {
  MapboxRouteRepository(this._token)
    : _dio = Dio(BaseOptions(baseUrl: 'https://api.mapbox.com/directions/v5/mapbox/driving', connectTimeout: _timeout, receiveTimeout: _timeout));

  static const _timeout = Duration(seconds: 12);
  final String _token;
  final Dio _dio;

  Future<RoutePath> _route(GeoPoint from, GeoPoint to, List<GeoPoint> avoid) async {
    final coords = '${from.lon},${from.lat};${to.lon},${to.lat}';
    try {
      final r = await _dio.get<Map<String, dynamic>>(
        '/$coords',
        queryParameters: {
          'geometries': 'geojson',
          'overview': 'full',
          'steps': 'false',
          'language': 'fr',
          // Le service accepte au plus 50 points a eviter.
          if (avoid.isNotEmpty) 'exclude': avoid.take(50).map((p) => 'point(${p.lon} ${p.lat})').join(','),
          'access_token': _token,
        },
      );
      final routes = (r.data?['routes'] as List?) ?? const [];
      if (routes.isEmpty) throw const NotFoundException();
      final route = routes.first as Map<String, dynamic>;
      final line = ((route['geometry'] as Map)['coordinates'] as List).cast<List<dynamic>>();
      final legs = (route['legs'] as List?) ?? const [];
      final summary = legs.isEmpty ? null : ((legs.first as Map)['summary'] as String?)?.trim();
      return RoutePath(
        points: [for (final c in line) GeoPoint((c[1] as num).toDouble(), (c[0] as num).toDouble())],
        duration: Duration(seconds: (route['duration'] as num).round()),
        distanceM: (route['distance'] as num).toDouble(),
        summary: summary == null || summary.isEmpty ? null : summary,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 422) throw const NotFoundException();
      throw const NetworkException();
    }
  }

  @override
  Future<RoutePlan> plan({required GeoPoint from, required GeoPoint to, required List<GeoPoint> avoid}) async {
    final results = await Future.wait([_route(from, to, avoid), if (avoid.isNotEmpty) _route(from, to, const [])]);
    final safe = results.first;
    final direct = results.length > 1 ? results[1] : null;
    // Si le trajet direct est le meme, il n'y a rien a eviter.
    final differs = direct != null && (direct.distanceM - safe.distanceM).abs() > 50;
    return RoutePlan(safe: safe, direct: differs ? direct : null, computedAt: DateTime.now());
  }
}

/// Itineraires de demonstration, sans service de calcul : une courbe qui s'ecarte des zones a eviter.
class MockRouteRepository implements RouteRepository {
  @override
  Future<RoutePlan> plan({required GeoPoint from, required GeoPoint to, required List<GeoPoint> avoid}) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    RoutePath path(double bend) {
      const n = 40;
      final dx = to.lon - from.lon, dy = to.lat - from.lat;
      final pts = [
        for (var i = 0; i <= n; i++)
          () {
            final t = i / n;
            final off = math.sin(t * math.pi) * bend;
            return GeoPoint(from.lat + dy * t + dx * off, from.lon + dx * t - dy * off);
          }(),
      ];
      var d = 0.0;
      for (var i = 1; i < pts.length; i++) {
        d += distanceMeters(pts[i - 1].lat, pts[i - 1].lon, pts[i].lat, pts[i].lon);
      }
      // Vitesse moyenne en ville aux heures de pluie : environ 25 km/h.
      return RoutePath(points: pts, distanceM: d * 1.3, duration: Duration(seconds: (d * 1.3 / 7).round()));
    }

    final direct = path(0.05);
    return RoutePlan(safe: path(avoid.isEmpty ? 0.05 : 0.28), direct: avoid.isEmpty ? null : direct, computedAt: DateTime.now());
  }
}
