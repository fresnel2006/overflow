import 'dart:math' as math;

final _rng = math.Random();

/// Latence reseau simulee, desactivee par defaut pour que l'app reste rapide avec les donnees fictives.
/// Pour revoir les etats de chargement : flutter run --dart-define=MOCK_LATENCY=true
const _simulateLatency = bool.fromEnvironment('MOCK_LATENCY');

Future<void> mockDelay([int minMs = 350, int maxMs = 900]) {
  if (!_simulateLatency) return Future.value();
  return Future.delayed(Duration(milliseconds: minMs + _rng.nextInt(math.max(1, maxMs - minMs))));
}
