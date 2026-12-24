import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/headers.dart';
import '../../emergency/data/emergency_repositories.dart';
import '../../emergency/presentation/emergency_providers.dart';
import '../../emergency/presentation/emergency_sheet.dart';

class HelpScreen extends ConsumerWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final contacts = ref.watch(emergencyContactsProvider).value ?? defaultEmergencyContacts;
    final faq = [(l.helpQ1, l.helpA1), (l.helpQ2, l.helpA2), (l.helpQ3, l.helpA3), (l.helpQ4, l.helpA4)];

    return SkyBackground(
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            PageHeader(title: l.helpTitle, fallback: Routes.profile),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                children: [
                  PrimaryButton(label: l.emergencyTitle, icon: LucideIcons.siren, color: AppColors.danger, onPressed: () => showEmergencySheet(context)),
                  SectionTitle(l.helpEmergency),
                  AppCard(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      children: [
                        for (final (i, c) in contacts.indexed) ...[
                          if (i > 0) const CardDivider(),
                          EmergencyContactRow(
                            contact: c,
                            showDescription: false,
                            // Ouvre le composeur avec le numero.
                            onCall: () async {
                              final messenger = ScaffoldMessenger.of(context);
                              final ok = await callNumber(c.number);
                              if (!ok) messenger.showSnackBar(SnackBar(content: Text(l.emergencyCallError(c.number))));
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                  SectionTitle(l.helpFaq),
                  AppCard(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      children: [
                        for (final (i, (q, a)) in faq.indexed) ...[
                          if (i > 0) const CardDivider(),
                          _Faq(question: q, answer: a, initiallyOpen: i == 0),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const OverflowLogo(size: 30),
                        const SizedBox(width: 14),
                        Expanded(child: Text(l.helpAbout, style: AppText.bodyMuted.copyWith(fontSize: 13))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Question depliable : chevron bleu ouvert, gris ferme.
class _Faq extends StatefulWidget {
  const _Faq({required this.question, required this.answer, this.initiallyOpen = false});
  final String question;
  final String answer;
  final bool initiallyOpen;

  @override
  State<_Faq> createState() => _FaqState();
}

class _FaqState extends State<_Faq> {
  late var _open = widget.initiallyOpen;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        button: true,
        expanded: _open,
        child: InkWell(
          onTap: () => setState(() => _open = !_open),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 16, 14),
              child: Row(
                children: [
                  Expanded(child: Text(widget.question, style: AppText.title.copyWith(fontSize: 15.5))),
                  const SizedBox(width: 12),
                  AnimatedRotation(
                    turns: _open ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(LucideIcons.chevronDown, size: 20, color: _open ? AppColors.primary : AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      AnimatedSize(
        duration: const Duration(milliseconds: 200),
        alignment: Alignment.topCenter,
        child: _open
            ? Padding(padding: const EdgeInsets.fromLTRB(18, 0, 18, 18), child: Text(widget.answer, style: AppText.bodyMuted.copyWith(fontSize: 15, height: 1.6)))
            : const SizedBox(width: double.infinity),
      ),
    ],
  );
}
