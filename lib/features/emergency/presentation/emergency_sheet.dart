import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/domain/commune.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/services/geocoding_service.dart';
import '../../../core/services/location_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/buttons.dart';
import '../../auth/presentation/auth_providers.dart';
import '../data/emergency_repositories.dart';
import '../domain/emergency.dart';
import 'emergency_providers.dart';
import 'voice_guide.dart';

/// Ouvre la fiche Urgence : appel direct des secours, SOS geolocalise, partage de position.
Future<void> showEmergencySheet(BuildContext context, {String? alertId}) {
  HapticFeedback.mediumImpact();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    builder: (_) => EmergencySheet(alertId: alertId),
  );
}

/// Ouvre le composeur avec le numero (aucune permission d'appel requise).
Future<bool> callNumber(String number) => launchUrl(Uri(scheme: 'tel', path: number));

extension EmergencyServiceStyle on EmergencyService {
  IconData get icon => switch (this) {
    EmergencyService.firefighters => LucideIcons.flame,
    EmergencyService.medical => LucideIcons.ambulance,
    EmergencyService.police => LucideIcons.shieldAlert,
    EmergencyService.gendarmerie => LucideIcons.badgeAlert,
    EmergencyService.civilProtection => LucideIcons.lifeBuoy,
    EmergencyService.other => LucideIcons.phoneCall,
  };
}

class EmergencySheet extends ConsumerStatefulWidget {
  const EmergencySheet({super.key, this.alertId});
  final String? alertId;

  @override
  ConsumerState<EmergencySheet> createState() => _EmergencySheetState();
}

class _EmergencySheetState extends ConsumerState<EmergencySheet> {
  var _sendingSos = false;
  var _sharing = false;
  SosReceipt? _receipt;
  String? _error;

  /// Position GPS si possible, sinon centre de la commune suivie.
  Future<(GeoPoint?, bool precise)> _position() async {
    try {
      return (await ref.read(locationServiceProvider).current(), true);
    } on LocationException {
      final c = communeByName(ref.read(userCommuneProvider));
      return (c == null ? null : GeoPoint(c.lat, c.lon), false);
    }
  }

  /// Adresse exacte (Mapbox) ; null hors connexion ou sans jeton : le SOS part quand meme.
  Future<Place?> _address(GeoPoint p) =>
      ref.read(geocodingServiceProvider).reverse(p.lat, p.lon).timeout(const Duration(seconds: 5), onTimeout: () => null);

  Future<void> _sendSos() async {
    final l = context.l10n;
    setState(() {
      _sendingSos = true;
      _error = null;
    });
    try {
      final (point, precise) = await _position();
      final address = precise ? await _address(point!) : null;
      final user = ref.read(currentUserProvider);
      final receipt = await ref.read(emergencyRepositoryProvider).sendSos(
        SosRequest(
          commune: address?.commune?.name ?? ref.read(userCommuneProvider),
          lat: point?.lat,
          lon: point?.lon,
          accuracyM: point?.accuracyM,
          address: address?.address,
          alertId: widget.alertId,
          phone: user?.phone,
        ),
      );
      if (mounted) setState(() => _receipt = receipt);
      HapticFeedback.heavyImpact();
    } on AppException catch (e) {
      if (mounted) setState(() => _error = e is NetworkException ? l.emergencySosOffline : describeError(l, e).message);
    } finally {
      if (mounted) setState(() => _sendingSos = false);
    }
  }

  Future<void> _shareBySms() async {
    final l = context.l10n;
    setState(() => _sharing = true);
    try {
      final (point, precise) = await _position();
      final Place? address = precise ? await _address(point!) : null;
      final String commune = address?.commune?.name ?? ref.read(userCommuneProvider);
      final near = address == null ? '' : ' ${l.emergencySmsNear(address.address)}';
      final link = point == null ? '' : ' https://maps.google.com/?q=${point.lat.toStringAsFixed(5)},${point.lon.toStringAsFixed(5)}';
      final where = '$near$link';
      final body = l.emergencySmsBody(commune, where);
      final ok = await launchUrl(Uri.parse('sms:?body=${Uri.encodeComponent(body)}'));
      if (!ok && mounted) setState(() => _error = l.emergencyLaunchError);
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  Future<void> _call(EmergencyContact c) async {
    HapticFeedback.selectionClick();
    final ok = await callNumber(c.number);
    if (!ok && mounted) setState(() => _error = context.l10n.emergencyCallError(c.number));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final contacts = ref.watch(emergencyContactsProvider).value ?? defaultEmergencyContacts;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.9),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 26 + MediaQuery.paddingOf(context).bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(color: Color(0xFFFDE7E8), shape: BoxShape.circle),
                  child: const Icon(LucideIcons.siren, color: AppColors.danger, size: 26),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.emergencyTitle, style: AppText.h2.copyWith(fontSize: 23)),
                      Text(l.emergencySubtitle, style: AppText.bodyMuted.copyWith(fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // SOS geolocalise vers les autorites.
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: _receipt == null
                  ? PrimaryButton(
                      key: const ValueKey('sos'),
                      label: l.emergencySendSos,
                      icon: LucideIcons.send,
                      color: AppColors.danger,
                      height: 60,
                      loading: _sendingSos,
                      onPressed: _sendSos,
                    )
                  : Container(
                      key: const ValueKey('sent'),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: AppColors.successSoft, borderRadius: BorderRadius.circular(AppRadius.md)),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(LucideIcons.circleCheck, color: AppColors.success, size: 22),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(l.emergencySosSent(_receipt!.id), style: AppText.title.copyWith(color: AppColors.successText)),
                                const SizedBox(height: 2),
                                Text(l.emergencySosSentDetail, style: AppText.caption.copyWith(color: AppColors.textPrimary)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: 7),
            Text(l.emergencySosHint, textAlign: TextAlign.center, style: AppText.bodyMuted.copyWith(fontSize: 12.5)),
            const SizedBox(height: 14),
            const VoiceGuideButton(),

            const SizedBox(height: 20),
            Text(l.emergencyCallTitle, style: AppText.h3),
            const SizedBox(height: 10),
            DecoratedBox(
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppRadius.lg), boxShadow: AppShadows.card),
              child: Material(
                type: MaterialType.transparency,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    children: [
                      for (final (i, c) in contacts.indexed) ...[
                        if (i > 0) const CardDivider(),
                        EmergencyContactRow(contact: c, onCall: () => _call(c)),
                      ],
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 14),
            OutlinePillButton(
              label: l.emergencyShareSms,
              loading: _sharing,
              leading: const Icon(LucideIcons.messageSquareShare, size: 19, color: AppColors.primary),
              onPressed: _shareBySms,
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center, style: AppText.caption.copyWith(color: AppColors.danger, fontSize: 12.5)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Une ligne par service : numero en grand, nom, motif, bouton vert d'appel.
class EmergencyContactRow extends StatelessWidget {
  const EmergencyContactRow({super.key, required this.contact, required this.onCall, this.showDescription = true});
  final EmergencyContact contact;
  final VoidCallback onCall;
  final bool showDescription;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Semantics(
      button: true,
      label: l.emergencyCallSemantics(contact.name, contact.number),
      excludeSemantics: true,
      child: InkWell(
        onTap: onCall,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 11, 14, 11),
          child: Row(
            children: [
              SizedBox(
                width: 50,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(contact.number, style: AppText.h2.copyWith(fontSize: 24, fontFeatures: const [FontFeature.tabularFigures()])),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(contact.name, style: AppText.title.copyWith(fontSize: 15)),
                    if (showDescription && contact.description != null) Text(contact.description!, style: AppText.bodyMuted.copyWith(fontSize: 12.5)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: AppColors.success.withValues(alpha: 0.6), offset: const Offset(0, 8), blurRadius: 16, spreadRadius: -6)],
                ),
                child: const Icon(LucideIcons.phone, size: 21, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bouton SOS rouge flottant, affiche quand la zone suivie est en danger.
class SosButton extends ConsumerWidget {
  const SosButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final show = ref.watch(inDangerZoneProvider);
    return AnimatedScale(
      scale: show ? 1 : 0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutBack,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: AppColors.dangerButton),
          boxShadow: AppShadows.button(AppColors.dangerButton.last),
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: BorderRadius.circular(22),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: show ? () => showEmergencySheet(context) : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(LucideIcons.siren, size: 22, color: Colors.white),
                  const SizedBox(width: 10),
                  Text(context.l10n.emergencySos, style: AppText.button.copyWith(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700, letterSpacing: 1)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
