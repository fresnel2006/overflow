/// Lieu sur ou attendre que l'eau baisse (ecole a etage, gymnase, centre de sante...),
/// recense par la mairie ou la protection civile.
class Shelter {
  const Shelter({required this.id, required this.name, required this.lat, required this.lon, this.details, this.commune});

  final String id;
  final String name;
  final double lat;
  final double lon;

  /// Ce qu'on y trouve ("Etage accessible, 300 places").
  final String? details;
  final String? commune;

  factory Shelter.fromJson(Map<String, dynamic> j) => Shelter(
    id: j['id'].toString(),
    name: j['name'] as String,
    lat: (j['lat'] as num).toDouble(),
    lon: (j['lon'] as num).toDouble(),
    details: j['details'] as String?,
    commune: j['commune'] as String?,
  );
}

abstract interface class ShelterRepository {
  /// Lieux surs autour du point donne.
  Future<List<Shelter>> fetchShelters({required double lat, required double lon});
}
