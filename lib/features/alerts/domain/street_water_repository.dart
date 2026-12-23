/// Reponse des habitants a "L'eau est-elle dans votre rue ?" sur une alerte.
class StreetWaterStatus {
  const StreetWaterStatus({this.yesCount, this.myAnswer});

  /// Nombre d'habitants ayant repondu oui ; null si le service ne le fournit pas.
  final int? yesCount;

  /// Reponse de l'utilisateur : true (oui), false (non) ou null (pas encore repondu).
  final bool? myAnswer;
}

abstract interface class StreetWaterRepository {
  Future<StreetWaterStatus> status(String alertId);
  Future<StreetWaterStatus> answer(String alertId, {required bool waterInStreet});
}
