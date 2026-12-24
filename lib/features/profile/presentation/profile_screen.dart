import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/water_waves.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../family/presentation/family_providers.dart';

/// Mon profil (maquette 30) : photo du Plateau en tete, carte d'identite, menu en icones rondes.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.profileLogoutConfirmTitle),
        content: Text(l.profileLogoutConfirmMessage),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.commonCancel)),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.profileLogout, style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600))),
        ],
      ),
    );
    if (ok == true) await ref.read(authRepositoryProvider).signOut();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final user = ref.watch(currentUserProvider);
    if (user == null) return const SizedBox.shrink();
    final top = MediaQuery.paddingOf(context).top;
    final relatives = ref.watch(relativesProvider).value?.where((r) => !r.pending).length;
    final place = user.commune == null ? l.profileNoZone : l.reportPlace(user.commune!);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ColoredBox(
        color: AppColors.background,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            SizedBox(
              height: 238 + top,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const ColoredBox(color: Color(0xFF1D74D2)),
                  Image.asset('assets/images/design/plateau_large.jpg', fit: BoxFit.cover, alignment: Alignment.topCenter, cacheWidth: 1080),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xD1105CBE), Color(0x2E1C73D7)],
                        stops: [0, 0.7],
                      ),
                    ),
                  ),
                  const Positioned(left: 0, right: 0, bottom: 0, child: WaterWaves(height: 96, crest: 18)),
                  Positioned(
                    left: 20,
                    right: 20,
                    top: top + 24,
                    child: Semantics(header: true, child: Text(l.profileTitle, style: AppText.h1.copyWith(color: Colors.white, fontSize: 25))),
                  ),
                ],
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -108),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Carte d'identite, l'avatar deborde au-dessus.
                    Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.topCenter,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 46),
                          child: AppCard(
                            onTap: () => context.go(Routes.personalInfo),
                            padding: const EdgeInsets.fromLTRB(18, 56, 18, 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  user.fullName.isEmpty ? Fmt.phone(user.phone ?? '') : user.fullName,
                                  textAlign: TextAlign.center,
                                  style: AppText.h2.copyWith(fontSize: 21, height: 1.25),
                                ),
                                Text(
                                  user.email ?? (user.phone == null ? l.profileNoEmail : Fmt.phone(user.phone!)),
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.bodyMuted.copyWith(fontSize: 13.5),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(LucideIcons.mapPin, size: 17, color: AppColors.primary),
                                    const SizedBox(width: 5),
                                    Flexible(child: Text(place, style: AppText.title.copyWith(fontSize: 14.5, color: AppColors.primary))),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        Container(
                          width: 92,
                          height: 92,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 5),
                            gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF2F8DE4), Color(0xFF0A55C8)]),
                            boxShadow: const [BoxShadow(color: Color(0x66123E78), offset: Offset(0, 10), blurRadius: 20, spreadRadius: -8)],
                          ),
                          child: ExcludeSemantics(child: Text(user.initials, style: AppText.h1.copyWith(color: Colors.white, fontSize: 27, height: 1))),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    AppCard(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Column(
                        children: [
                          MenuRow(icon: LucideIcons.user, label: l.profilePersonalInfo, onTap: () => context.go(Routes.personalInfo)),
                          const CardDivider(),
                          MenuRow(icon: LucideIcons.mapPin, label: l.profileZone, subtitle: place, onTap: () => context.go(Routes.zone)),
                          const CardDivider(),
                          MenuRow(icon: LucideIcons.users, label: l.familyTitle, subtitle: relatives == null ? l.profileFamilySubtitle : l.profileFamilyCount(relatives), onTap: () => context.push(Routes.family)),
                          const CardDivider(),
                          MenuRow(icon: LucideIcons.slidersHorizontal, label: l.profileSettings, onTap: () => context.go(Routes.settings)),
                          const CardDivider(),
                          MenuRow(icon: LucideIcons.circleQuestionMark, label: l.profileHelp, onTap: () => context.go(Routes.help)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    AppCard(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: MenuRow(
                        icon: LucideIcons.logOut,
                        label: l.profileLogout,
                        color: AppColors.danger,
                        background: AppColors.dangerSoft,
                        showChevron: false,
                        onTap: () => _logout(context, ref),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ligne de menu : icone dans un cercle bleu pale, titre, sous-titre facultatif, chevron.
class MenuRow extends StatelessWidget {
  const MenuRow({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
    this.subtitle,
    this.trailing,
    this.color = AppColors.textPrimary,
    this.background = AppColors.primarySoft,
    this.showChevron = true,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color color;
  final Color background;
  final bool showChevron;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 66),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        child: Row(
          children: [
            IconTile.circle(icon: icon, color: color == AppColors.textPrimary ? AppColors.primary : color, background: background, size: 44, iconSize: 21),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppText.title.copyWith(fontSize: 15.5, fontWeight: FontWeight.w500, color: color)),
                  if (subtitle != null) Text(subtitle!, style: AppText.bodyMuted.copyWith(fontSize: 13)),
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 10), trailing!],
            if (showChevron && onTap != null) ...[const SizedBox(width: 8), const Icon(LucideIcons.chevronRight, size: 19, color: AppColors.textSecondary)],
          ],
        ),
      ),
    ),
  );
}
