import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/photo_sheet.dart';
import '../domain/kit.dart';
import 'kit_providers.dart';

extension KitItemStyle on KitItem {
  String label(AppLocalizations l) => switch (this) {
    KitItem.waterFood => l.kitWaterFood,
    KitItem.torch => l.kitTorch,
    KitItem.powerBank => l.kitPowerBank,
    KitItem.idCopies => l.kitIdCopies,
    KitItem.firstAid => l.kitFirstAid,
    KitItem.medicine => l.kitMedicine,
    KitItem.paperNumbers => l.kitPaperNumbers,
  };

  IconData get icon => switch (this) {
    KitItem.waterFood => LucideIcons.milk,
    KitItem.torch => LucideIcons.flashlight,
    KitItem.powerBank => LucideIcons.batteryCharging,
    KitItem.idCopies => LucideIcons.idCard,
    KitItem.firstAid => LucideIcons.briefcaseMedical,
    KitItem.medicine => LucideIcons.pill,
    KitItem.paperNumbers => LucideIcons.notebookPen,
  };
}

/// Mon kit d'urgence (maquette 21) : liste a cocher gardee sur le telephone.
class KitScreen extends ConsumerWidget {
  const KitScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final kit = ref.watch(kitProvider);
    final notifier = ref.read(kitProvider.notifier);
    final done = kit.ready.length;
    final total = KitItem.values.length;

    Future<void> toggleReminder() async {
      final on = !kit.reminder;
      notifier.setReminder(on);
      if (on) await ref.read(notificationServiceProvider).requestPermission();
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(on ? l.kitReminderOn : l.kitReminderOff)));
      }
    }

    return Scaffold(
      body: PhotoSheetPage(
        photoHeight: 286,
        fallback: Routes.home,
        photo: Image.asset('assets/images/design/kit.jpg', fit: BoxFit.cover, cacheWidth: 1080),
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 26, 20, 28 + MediaQuery.paddingOf(context).bottom),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(child: Text(l.kitTitle, style: AppText.h1.copyWith(fontSize: 25, height: 1.2))),
                  Semantics(
                    label: l.kitProgressSemantics(done, total),
                    excludeSemantics: true,
                    child: Text('$done/$total', style: AppText.h2.copyWith(fontSize: 22, color: AppColors.success)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: LinearProgressIndicator(value: done / total, minHeight: 10, color: AppColors.success, backgroundColor: const Color(0xFFE1EAF4)),
              ),
              const SizedBox(height: 14),
              Text(l.kitHint, style: AppText.bodyMuted.copyWith(fontSize: 14, height: 1.5)),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 4),
                decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(22)),
                child: Column(
                  children: [
                    for (final (i, item) in KitItem.values.indexed) ...[
                      if (i > 0) const CardDivider(),
                      _KitRow(item: item, ready: kit.ready.contains(item), onTap: () => notifier.toggle(item)),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),
              if (kit.reminder)
                OutlinePillButton(label: l.kitReminderPlanned, leading: const Icon(LucideIcons.bellRing, size: 19, color: AppColors.primary), onPressed: toggleReminder)
              else
                PrimaryButton(label: l.kitRemindMe, icon: LucideIcons.bell, onPressed: toggleReminder),
              const SizedBox(height: 10),
              Text(l.kitOffline, textAlign: TextAlign.center, style: AppText.bodyMuted.copyWith(fontSize: 12.5)),
            ],
          ),
        ),
      ),
    );
  }
}

class _KitRow extends StatelessWidget {
  const _KitRow({required this.item, required this.ready, required this.onTap});
  final KitItem item;
  final bool ready;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    checked: ready,
    child: InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Icon(item.icon, size: 21, color: AppColors.textSecondary),
              const SizedBox(width: 14),
              Expanded(
                child: Text(item.label(context.l10n), style: AppText.body.copyWith(fontSize: 15, fontWeight: FontWeight.w500, color: ready ? AppColors.textSecondary : AppColors.textPrimary)),
              ),
              const SizedBox(width: 10),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: ready ? AppColors.success : AppColors.surface,
                  shape: BoxShape.circle,
                  border: ready ? null : Border.all(color: const Color(0xFFB9CADC), width: 2),
                ),
                child: ready ? const Icon(LucideIcons.check, size: 17, color: Colors.white) : null,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
