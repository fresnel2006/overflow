import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/saved_trip.dart';

/// Trajets gardes sur le telephone.
class LocalTripRepository implements TripRepository {
  LocalTripRepository(this._prefs);
  final SharedPreferences _prefs;
  static const _key = 'trips.saved';

  @override
  List<SavedTrip> load() {
    final raw = _prefs.getString(_key);
    if (raw == null) return const [];
    try {
      return [for (final j in jsonDecode(raw) as List) SavedTrip.fromJson((j as Map).cast<String, dynamic>())];
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> save(List<SavedTrip> trips) => _prefs.setString(_key, jsonEncode([for (final t in trips) t.toJson()]));
}
