import 'package:shared_preferences/shared_preferences.dart';

import '../domain/kit.dart';

/// Liste gardee sur le telephone : elle reste disponible sans internet.
class LocalKitRepository implements KitRepository {
  LocalKitRepository(this._prefs);
  final SharedPreferences _prefs;

  static const _readyKey = 'kit.ready';
  static const _reminderKey = 'kit.reminder';
  static const _yearKey = 'kit.reminderYear';

  @override
  KitState load() {
    final names = _prefs.getStringList(_readyKey) ?? const [];
    return KitState(
      ready: {for (final i in KitItem.values) if (names.contains(i.name)) i},
      reminder: _prefs.getBool(_reminderKey) ?? false,
      lastReminderYear: _prefs.getInt(_yearKey),
    );
  }

  @override
  Future<void> save(KitState state) async {
    await _prefs.setStringList(_readyKey, [for (final i in state.ready) i.name]);
    await _prefs.setBool(_reminderKey, state.reminder);
    if (state.lastReminderYear != null) await _prefs.setInt(_yearKey, state.lastReminderYear!);
  }
}
