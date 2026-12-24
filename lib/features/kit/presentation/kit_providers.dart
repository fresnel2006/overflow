import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/preferences.dart';
import '../data/kit_repository.dart';
import '../domain/kit.dart';

final kitRepositoryProvider = Provider<KitRepository>((ref) => LocalKitRepository(ref.watch(sharedPreferencesProvider)));

class KitNotifier extends Notifier<KitState> {
  @override
  KitState build() => ref.watch(kitRepositoryProvider).load();

  void _set(KitState next) {
    state = next;
    ref.read(kitRepositoryProvider).save(next);
  }

  void toggle(KitItem item) {
    final ready = {...state.ready};
    if (!ready.remove(item)) ready.add(item);
    _set(state.copyWith(ready: ready));
  }

  void setReminder(bool on) => _set(state.copyWith(reminder: on));

  /// Vrai si le rappel doit partir maintenant : en mars ou avril, avant la grande saison
  /// des pluies d'Abidjan (mai a juillet), une fois par an, tant que le sac n'est pas pret.
  bool reminderDue(DateTime now) =>
      state.reminder && !state.complete && (now.month == 3 || now.month == 4) && state.lastReminderYear != now.year;

  void markReminded(DateTime now) => _set(state.copyWith(lastReminderYear: now.year));
}

final kitProvider = NotifierProvider<KitNotifier, KitState>(KitNotifier.new);
