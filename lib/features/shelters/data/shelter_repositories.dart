import '../../../core/network/api_client.dart';
import '../domain/shelter.dart';

/// Lieux surs fictifs pour la demonstration.
class MockShelterRepository implements ShelterRepository {
  static const _shelters = [
    Shelter(id: 'ls-1', name: 'École primaire d\'Angré', lat: 5.3958, lon: -3.9905, details: 'Étage accessible, 300 places', commune: 'Cocody'),
    Shelter(id: 'ls-2', name: 'Gymnase municipal', lat: 5.3880, lon: -3.9950, details: 'Ouvert jour et nuit, eau potable', commune: 'Cocody'),
    Shelter(id: 'ls-3', name: 'Centre de santé de la Riviera', lat: 5.3700, lon: -3.9740, details: 'Soins sur place', commune: 'Cocody'),
    Shelter(id: 'ls-4', name: 'Lycée moderne de Yopougon', lat: 5.3420, lon: -4.0700, details: 'Étage accessible, 500 places', commune: 'Yopougon'),
    Shelter(id: 'ls-5', name: 'Mairie d\'Abobo', lat: 5.4180, lon: -4.0200, details: 'Salle des fêtes, eau potable', commune: 'Abobo'),
    Shelter(id: 'ls-6', name: 'Collège de Koumassi', lat: 5.2980, lon: -3.9520, details: 'Étage accessible, 250 places', commune: 'Koumassi'),
    Shelter(id: 'ls-7', name: 'Palais des sports de Treichville', lat: 5.2990, lon: -4.0050, details: 'Ouvert jour et nuit', commune: 'Treichville'),
    Shelter(id: 'ls-8', name: 'Centre social du Plateau', lat: 5.3250, lon: -4.0200, details: 'Repas et couvertures', commune: 'Plateau'),
  ];

  @override
  Future<List<Shelter>> fetchShelters({required double lat, required double lon}) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return _shelters;
  }
}

class ApiShelterRepository implements ShelterRepository {
  ApiShelterRepository(this._api);
  final ApiClient _api;

  @override
  Future<List<Shelter>> fetchShelters({required double lat, required double lon}) async {
    final data = await _api.get<List<dynamic>>('/shelters', query: {'lat': lat, 'lon': lon});
    return [for (final j in data) Shelter.fromJson(j as Map<String, dynamic>)];
  }
}
