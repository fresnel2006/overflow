import '../../../core/utils/formatters.dart';

/// Derniere nouvelle donnee par un proche.
enum SafetyStatus {
  safe,
  needHelp;

  static SafetyStatus? fromName(String? v) => switch (v) {
    'safe' => SafetyStatus.safe,
    'need_help' => SafetyStatus.needHelp,
    _ => null,
  };

  String get apiName => this == SafetyStatus.safe ? 'safe' : 'need_help';
}

/// Proche suivi. On voit le niveau de sa commune, jamais sa position exacte.
class Relative {
  const Relative({required this.id, required this.name, required this.phone, this.commune, this.status, this.statusAt, this.pending = false});

  final String id;
  final String name;
  final String phone;

  /// Commune suivie par le proche (null tant qu'il n'a pas accepte l'invitation).
  final String? commune;
  final SafetyStatus? status;
  final DateTime? statusAt;

  /// Invitation pas encore acceptee.
  final bool pending;

  factory Relative.fromJson(Map<String, dynamic> j) => Relative(
    id: j['id'].toString(),
    name: j['name'] as String,
    phone: j['phone'].toString(),
    commune: j['commune'] as String?,
    status: SafetyStatus.fromName(j['status'] as String?),
    statusAt: j['status_at'] == null ? null : parseDate(j['status_at']),
    pending: j['pending'] as bool? ?? false,
  );
}

abstract interface class FamilyRepository {
  Future<List<Relative>> fetchRelatives();

  /// Previent tous les proches ("Je suis en securite" ou "J'ai besoin d'aide").
  Future<void> sendStatus(SafetyStatus status);

  /// Invite un proche par son numero ; il doit accepter avant d'apparaitre.
  Future<Relative> invite({required String name, required String phone});

  Future<void> remove(String id);
}
