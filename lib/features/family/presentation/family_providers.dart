import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/domain/severity.dart';
import '../../../core/network/api_client.dart';
import '../../water_levels/presentation/station_providers.dart';
import '../data/family_repositories.dart';
import '../domain/family.dart';

final familyRepositoryProvider = Provider<FamilyRepository>((ref) {
  if (ref.watch(appConfigProvider).useMocks) return MockFamilyRepository();
  return ApiFamilyRepository(ref.watch(apiClientProvider));
});

final relativesProvider = FutureProvider<List<Relative>>((ref) => ref.watch(familyRepositoryProvider).fetchRelatives());

/// Pire niveau mesure par commune, d'apres les capteurs en temps reel.
final communeSeverityProvider = Provider<Map<String, Severity>>((ref) {
  final stations = ref.watch(stationsProvider).value ?? const [];
  final out = <String, Severity>{};
  for (final s in stations) {
    final prev = out[s.commune];
    if (prev == null || s.severity > prev) out[s.commune] = s.severity;
  }
  return out;
});
