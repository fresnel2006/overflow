import '../../../core/network/api_client.dart';
import '../domain/family.dart';

/// Proches fictifs pour la demonstration, gardes en memoire pendant la session.
class MockFamilyRepository implements FamilyRepository {
  MockFamilyRepository() {
    final now = DateTime.now();
    _relatives = [
      Relative(id: 'p1', name: 'Maman', phone: '+2250701020304', commune: 'Yopougon', status: SafetyStatus.safe, statusAt: now.subtract(const Duration(minutes: 10))),
      const Relative(id: 'p2', name: 'Kouadio', phone: '+2250505060708', commune: 'Koumassi'),
      Relative(id: 'p3', name: 'Awa', phone: '+2250709101112', commune: 'Marcory', status: SafetyStatus.safe, statusAt: now.subtract(const Duration(minutes: 24))),
      const Relative(id: 'p4', name: 'Tonton Seydou', phone: '+2250113141516', commune: 'Abobo'),
    ];
  }

  late List<Relative> _relatives;

  @override
  Future<List<Relative>> fetchRelatives() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return List.unmodifiable(_relatives);
  }

  @override
  Future<void> sendStatus(SafetyStatus status) => Future<void>.delayed(const Duration(milliseconds: 600));

  @override
  Future<Relative> invite({required String name, required String phone}) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final r = Relative(id: 'p${DateTime.now().millisecondsSinceEpoch}', name: name, phone: phone, pending: true);
    _relatives = [..._relatives, r];
    return r;
  }

  @override
  Future<void> remove(String id) async => _relatives = [for (final r in _relatives) if (r.id != id) r];
}

class ApiFamilyRepository implements FamilyRepository {
  ApiFamilyRepository(this._api);
  final ApiClient _api;

  @override
  Future<List<Relative>> fetchRelatives() async {
    final data = await _api.get<List<dynamic>>('/family');
    return [for (final j in data) Relative.fromJson(j as Map<String, dynamic>)];
  }

  @override
  Future<void> sendStatus(SafetyStatus status) => _api.post<dynamic>('/family/status', data: {'status': status.apiName});

  @override
  Future<Relative> invite({required String name, required String phone}) async =>
      Relative.fromJson(await _api.post<Map<String, dynamic>>('/family/invite', data: {'name': name, 'phone': phone}));

  @override
  Future<void> remove(String id) => _api.delete<dynamic>('/family/$id');
}
