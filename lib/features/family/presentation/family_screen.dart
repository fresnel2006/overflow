import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/domain/severity.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/badges.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/headers.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/water_waves.dart';
import '../../emergency/presentation/emergency_sheet.dart' show callNumber;
import '../domain/family.dart';
import 'family_providers.dart';

/// Mes proches (maquette 33) : prevenir d'un geste et voir ou ils en sont.
class FamilyScreen extends ConsumerStatefulWidget {
  const FamilyScreen({super.key});

  @override
  ConsumerState<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends ConsumerState<FamilyScreen> {
  SafetyStatus? _sending;

  Future<void> _send(SafetyStatus status) async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sending = status);
    try {
      await ref.read(familyRepositoryProvider).sendStatus(status);
      messenger.showSnackBar(SnackBar(content: Text(status == SafetyStatus.safe ? l.familySafeSent : l.familyHelpSent)));
    } on AppException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(describeError(l, e).message)));
    } finally {
      if (mounted) setState(() => _sending = null);
    }
  }

  Future<void> _add() async {
    final l = context.l10n;
    final added = await showModalBottomSheet<bool>(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => const _InviteSheet());
    if (added == true && mounted) {
      ref.invalidate(relativesProvider);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.familyInviteSent)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final relatives = ref.watch(relativesProvider);
    final count = relatives.value?.where((r) => !r.pending).length ?? 0;
    return Scaffold(
      body: SkyBackground(
        child: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            onRefresh: () => ref.refresh(relativesProvider.future),
            child: ListView(
              padding: EdgeInsets.fromLTRB(0, 0, 0, 28 + MediaQuery.paddingOf(context).bottom),
              children: [
                PageHeader(
                  title: l.familyTitle,
                  fallback: Routes.profile,
                  trailing: CircleIconButton(icon: LucideIcons.userPlus, size: 46, iconColor: AppColors.primary, tooltip: l.familyAdd, onPressed: _add),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                  child: _SafeCard(count: count, sending: _sending == SafetyStatus.safe, onSafe: () => _send(SafetyStatus.safe)),
                ),
                Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: SectionTitle(l.familyWhere, padding: const EdgeInsets.fromLTRB(0, 26, 0, 12))),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: switch (relatives) {
                    AsyncValue(hasValue: true, :final value) when value!.isEmpty => AppCard(
                      child: EmptyView(message: l.familyEmpty, icon: LucideIcons.users),
                    ),
                    AsyncValue(hasValue: true, :final value) => AppCard(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        children: [
                          for (final (i, r) in value!.indexed) ...[
                            if (i > 0) const CardDivider(),
                            _RelativeRow(relative: r),
                          ],
                        ],
                      ),
                    ),
                    AsyncValue(:final error?) => ErrorView(error: error, compact: true, onRetry: () => ref.invalidate(relativesProvider)),
                    _ => const SkeletonList(count: 3),
                  },
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: OutlinePillButton(
                    label: l.familyNeedHelp,
                    foreground: AppColors.danger,
                    loading: _sending == SafetyStatus.needHelp,
                    leading: const Icon(LucideIcons.siren, size: 19, color: AppColors.danger),
                    onPressed: _sending == null ? () => _send(SafetyStatus.needHelp) : null,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 14, 28, 0),
                  child: Text(l.familyPrivacy, textAlign: TextAlign.center, style: AppText.bodyMuted.copyWith(fontSize: 12.5)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Carte bleue "Tout va bien de votre cote ?" avec le bouton pose dans l'eau.
class _SafeCard extends StatelessWidget {
  const _SafeCard({required this.count, required this.sending, required this.onSafe});
  final int count;
  final bool sending;
  final VoidCallback onSafe;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [BoxShadow(color: Color(0x8C12488C), offset: Offset(0, 18), blurRadius: 36, spreadRadius: -16)],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: DecoratedBox(
          decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF2272E4), Color(0xFF0A55C8)])),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.familySafeQuestion, style: AppText.h2.copyWith(color: Colors.white, fontSize: 20.5, height: 1.25)),
                    const SizedBox(height: 4),
                    Text(l.familySafeHint(count), style: AppText.body.copyWith(color: Colors.white, fontSize: 14.5, height: 1.55)),
                  ],
                ),
              ),
              WaterWaves(
                height: 104,
                crest: 22,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: PrimaryButton(label: l.familyImSafe, icon: LucideIcons.check, color: Colors.white, foreground: const Color(0xFF0F7A37), loading: sending, onPressed: onSafe),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RelativeRow extends ConsumerWidget {
  const _RelativeRow({required this.relative});
  final Relative relative;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final r = relative;
    final severity = r.commune == null ? null : ref.watch(communeSeverityProvider.select((m) => m[r.commune!]));
    final (avatarBg, avatarFg) = switch (severity) {
      Severity.danger => (AppColors.dangerSoft, AppColors.danger),
      Severity.vigilance => (const Color(0xFFFEF1CF), const Color(0xFF8A5A00)),
      _ => (AppColors.primarySoft, AppColors.primary),
    };
    final safe = r.status == SafetyStatus.safe;
    final help = r.status == SafetyStatus.needHelp;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: avatarBg, shape: BoxShape.circle),
            child: Text(Fmt.initials(r.name), style: AppText.title.copyWith(color: avatarFg, fontSize: 16, fontWeight: FontWeight.w700, height: 1)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r.name, style: AppText.title.copyWith(fontSize: 15.5)),
                Padding(
                  padding: const EdgeInsets.only(top: 2, bottom: 4),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(r.pending ? l.familyPending : (r.commune ?? '-'), style: AppText.body.copyWith(fontSize: 13)),
                      if (severity != null) SeverityBadge(severity),
                    ],
                  ),
                ),
                if (!r.pending)
                  Row(
                    children: [
                      Icon(
                        safe ? LucideIcons.circleCheck : (help ? LucideIcons.siren : LucideIcons.clock),
                        size: 15,
                        color: safe ? AppColors.successText : (help ? AppColors.danger : AppColors.textSecondary),
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          safe ? l.familyStatusSafe(Fmt.time(r.statusAt!)) : (help ? l.familyStatusHelp(Fmt.time(r.statusAt!)) : l.familyNoAnswer),
                          style: AppText.bodyMuted.copyWith(
                            fontSize: 12.5,
                            fontWeight: safe || help ? FontWeight.w600 : FontWeight.w400,
                            color: safe ? AppColors.successText : (help ? AppColors.danger : null),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          _CallButton(name: r.name, phone: r.phone),
        ],
      ),
    );
  }
}

class _CallButton extends StatelessWidget {
  const _CallButton({required this.name, required this.phone});
  final String name;
  final String phone;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Tooltip(
      message: l.familyCall(name),
      child: Material(
        color: AppColors.success,
        shape: const CircleBorder(),
        elevation: 0,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () async {
            final messenger = ScaffoldMessenger.of(context);
            if (!await callNumber(phone)) messenger.showSnackBar(SnackBar(content: Text(l.emergencyCallError(phone))));
          },
          child: const SizedBox(width: 46, height: 46, child: Icon(LucideIcons.phone, size: 21, color: Colors.white)),
        ),
      ),
    );
  }
}

/// Invitation d'un proche : nom et numero.
class _InviteSheet extends ConsumerStatefulWidget {
  const _InviteSheet();

  @override
  ConsumerState<_InviteSheet> createState() => _InviteSheetState();
}

class _InviteSheetState extends ConsumerState<_InviteSheet> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  var _sending = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _invite() async {
    final l = context.l10n;
    final digits = _phone.text.replaceAll(RegExp(r'\D'), '');
    if (_name.text.trim().length < 2 || digits.length < 8) {
      setState(() => _error = l.familyInviteInvalid);
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref.read(familyRepositoryProvider).invite(name: _name.text.trim(), phone: digits.startsWith('225') ? '+$digits' : '+225$digits');
      if (mounted) Navigator.pop(context, true);
    } on AppException catch (e) {
      if (mounted) setState(() => _error = describeError(l, e).message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.familyAdd, style: AppText.h3),
          const SizedBox(height: 6),
          Text(l.familyInviteHint, style: AppText.bodyMuted.copyWith(fontSize: 13.5)),
          const SizedBox(height: 16),
          TextField(controller: _name, textCapitalization: TextCapitalization.words, decoration: InputDecoration(labelText: l.familyInviteName, prefixIcon: const Icon(LucideIcons.user, size: 20))),
          const SizedBox(height: 12),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(labelText: l.authPhoneLabel, prefixIcon: const Icon(LucideIcons.phone, size: 20), errorText: _error),
          ),
          const SizedBox(height: 18),
          PrimaryButton(label: l.familyInviteSend, loading: _sending, onPressed: _invite),
        ],
      ),
    );
  }
}
