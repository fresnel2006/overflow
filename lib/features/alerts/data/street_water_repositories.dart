import '../../../core/mock/mock_latency.dart';
import '../domain/street_water_repository.dart';

/// Donnees de demonstration : un compteur de reponses par alerte.
class MockStreetWaterRepository implements StreetWaterRepository {
  final _answers = <String, bool>{};

  int _seed(String alertId) => 8 + alertId.hashCode.abs() % 30;

  StreetWaterStatus _status(String alertId) {
    final mine = _answers[alertId];
    return StreetWaterStatus(yesCount: _seed(alertId) + (mine == true ? 1 : 0), myAnswer: mine);
  }

  @override
  Future<StreetWaterStatus> status(String alertId) async {
    await mockDelay(150, 350);
    return _status(alertId);
  }

  @override
  Future<StreetWaterStatus> answer(String alertId, {required bool waterInStreet}) async {
    await mockDelay(200, 400);
    _answers[alertId] = waterInStreet;
    return _status(alertId);
  }
}

/// Sans service de signalement collectif, la reponse est seulement gardee sur le telephone.
class LocalStreetWaterRepository implements StreetWaterRepository {
  final _answers = <String, bool>{};

  @override
  Future<StreetWaterStatus> status(String alertId) async => StreetWaterStatus(myAnswer: _answers[alertId]);

  @override
  Future<StreetWaterStatus> answer(String alertId, {required bool waterInStreet}) async {
    _answers[alertId] = waterInStreet;
    return StreetWaterStatus(myAnswer: waterInStreet);
  }
}
