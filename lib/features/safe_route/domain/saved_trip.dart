import '../../../core/services/location_service.dart';

/// Lieu nomme (depart ou arrivee d'un trajet).
class NamedPoint {
  const NamedPoint(this.name, this.point);
  final String name;
  final GeoPoint point;

  @override
  bool operator ==(Object other) => other is NamedPoint && other.name == name && other.point.lat == point.lat && other.point.lon == point.lon;

  @override
  int get hashCode => Object.hash(name, point.lat, point.lon);

  Map<String, dynamic> toJson() => {'name': name, 'lat': point.lat, 'lon': point.lon};

  factory NamedPoint.fromJson(Map<String, dynamic> j) =>
      NamedPoint(j['name'] as String, GeoPoint((j['lat'] as num).toDouble(), (j['lon'] as num).toDouble()));
}

/// Trajet enregistre (maison, travail, ecole) : on previent l'utilisateur quand l'eau le coupe.
class SavedTrip {
  const SavedTrip({required this.id, required this.from, required this.to, required this.savedAt});

  final String id;
  final NamedPoint from;
  final NamedPoint to;
  final DateTime savedAt;

  Map<String, dynamic> toJson() => {'id': id, 'from': from.toJson(), 'to': to.toJson(), 'saved_at': savedAt.toIso8601String()};

  factory SavedTrip.fromJson(Map<String, dynamic> j) => SavedTrip(
    id: j['id'] as String,
    from: NamedPoint.fromJson((j['from'] as Map).cast<String, dynamic>()),
    to: NamedPoint.fromJson((j['to'] as Map).cast<String, dynamic>()),
    savedAt: DateTime.parse(j['saved_at'] as String),
  );
}

abstract interface class TripRepository {
  List<SavedTrip> load();
  Future<void> save(List<SavedTrip> trips);
}
