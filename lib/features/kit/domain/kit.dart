/// Objets du sac d'urgence a preparer avant la saison des pluies.
enum KitItem { waterFood, torch, powerBank, idCopies, firstAid, medicine, paperNumbers }

/// Etat de la liste : objets prets et rappel avant les pluies.
class KitState {
  const KitState({this.ready = const {}, this.reminder = false, this.lastReminderYear});

  final Set<KitItem> ready;
  final bool reminder;

  /// Annee du dernier rappel envoye (un seul par saison).
  final int? lastReminderYear;

  bool get complete => ready.length == KitItem.values.length;

  KitState copyWith({Set<KitItem>? ready, bool? reminder, int? lastReminderYear}) =>
      KitState(ready: ready ?? this.ready, reminder: reminder ?? this.reminder, lastReminderYear: lastReminderYear ?? this.lastReminderYear);
}

abstract interface class KitRepository {
  KitState load();
  Future<void> save(KitState state);
}
