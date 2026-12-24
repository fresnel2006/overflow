import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/config/app_config.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/headers.dart';
import '../../alerts/presentation/alert_providers.dart';
import '../../auth/presentation/auth_providers.dart';
import 'profile_screen.dart' show MenuRow;
import 'settings_providers.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  var _testing = false;

  Future<void> _testAlert() async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _testing = true);
    try {
      await ref.read(alertRepositoryProvider).requestTestAlert(ref.read(userCommuneProvider));
      messenger.showSnackBar(SnackBar(content: Text(l.settingsTestAlertSent)));
    } on AppException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(describeError(l, e).message)));
    } finally {
      if (mounted) setState(() => _testing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final prefs = ref.watch(notificationPrefsProvider);
    final notifier = ref.read(notificationPrefsProvider.notifier);
    final config = ref.watch(appConfigProvider);

    return SkyBackground(
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            PageHeader(title: l.settingsTitle, fallback: Routes.profile),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                children: [
                  SectionTitle(l.settingsNotifications, padding: const EdgeInsets.only(bottom: 14)),
                  AppCard(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Column(
                      children: [
                        _SwitchRow(icon: LucideIcons.bellRing, title: l.settingsPushAlerts, subtitle: l.settingsPushAlertsDesc, value: prefs.push, onChanged: (v) => notifier.update(prefs.copyWith(push: v))),
                        const CardDivider(),
                        _SwitchRow(icon: LucideIcons.bell, title: l.settingsVigilance, subtitle: l.settingsVigilanceDesc, value: prefs.vigilance, onChanged: (v) => notifier.update(prefs.copyWith(vigilance: v))),
                        const CardDivider(),
                        _SwitchRow(icon: LucideIcons.globe, title: l.settingsAllZones, subtitle: l.settingsAllZonesDesc, value: prefs.allCommunes, onChanged: (v) => notifier.update(prefs.copyWith(allCommunes: v))),
                        const CardDivider(),
                        _SwitchRow(icon: LucideIcons.messageSquareText, title: l.settingsSms, subtitle: l.settingsSmsDesc, value: prefs.sms, onChanged: (v) => notifier.update(prefs.copyWith(sms: v))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinePillButton(
                    label: l.settingsTestAlert,
                    loading: _testing,
                    leading: const Icon(LucideIcons.siren, size: 19, color: AppColors.primary),
                    onPressed: _testAlert,
                  ),
                  SectionTitle(l.settingsDisplay),
                  AppCard(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: MenuRow(icon: LucideIcons.volume2, label: l.simpleModeTitle, subtitle: l.settingsSimpleModeDesc, onTap: () => context.push(Routes.simpleMode)),
                  ),
                  SectionTitle(l.settingsData),
                  AppCard(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Column(
                      children: [
                        MenuRow(icon: LucideIcons.radio, label: l.settingsDataSource, trailing: _Value(config.useMocks ? l.settingsDataMock : l.settingsDataLive)),
                        const CardDivider(),
                        MenuRow(icon: LucideIcons.languages, label: l.settingsLanguage, trailing: _Value(l.settingsLanguageValue)),
                      ],
                    ),
                  ),
                  SectionTitle(l.settingsAbout),
                  AppCard(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Column(
                      children: [
                        MenuRow(icon: LucideIcons.info, label: l.settingsVersion, trailing: const _Value('1.0.0')),
                        const CardDivider(),
                        MenuRow(icon: LucideIcons.fileText, label: l.settingsTerms, onTap: () => context.push(Routes.terms)),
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

/// Valeur grise alignee a droite d'une ligne.
class _Value extends StatelessWidget {
  const _Value(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.4),
    child: Text(text, textAlign: TextAlign.end, textWidthBasis: TextWidthBasis.longestLine, style: AppText.bodyMuted.copyWith(fontSize: 14.5)),
  );
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({required this.icon, required this.title, required this.subtitle, required this.value, required this.onChanged});
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 11, 12, 11),
        child: Row(
          children: [
            IconTile.circle(icon: icon, color: AppColors.primary, background: AppColors.primarySoft, size: 44, iconSize: 21),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppText.title.copyWith(fontSize: 15.5, fontWeight: FontWeight.w500)),
                  Text(subtitle, style: AppText.bodyMuted.copyWith(fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Switch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    ),
  );
}
