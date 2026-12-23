import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/l10n.dart';
import '../network/connectivity_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'water_waves.dart';

/// Vagues bleu nuit collees en bas des ecrans d'authentification, avec "Ensemble, anticipons les inondations."
class AuthInfoBanner extends StatelessWidget {
  const AuthInfoBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return WaterWaves(
      height: 132 + bottom,
      padding: EdgeInsets.fromLTRB(20, 40, 20, 26 + bottom),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.authBannerTitle, maxLines: 2, style: AppText.title.copyWith(fontSize: 15.5, color: Colors.white)),
          const SizedBox(height: 3),
          Text(l.authBannerSubtitle, maxLines: 1, style: AppText.caption.copyWith(color: AppColors.waterCrest)),
        ],
      ),
    );
  }
}

/// Bandeau affiche en haut de l'application quand l'appareil perd le reseau.
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offline = ref.isOffline;
    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      child: !offline
          ? const SizedBox(width: double.infinity)
          : Material(
              color: AppColors.textPrimary,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      const Icon(LucideIcons.wifiOff, size: 16, color: Colors.white),
                      const SizedBox(width: 10),
                      Expanded(child: Text(context.l10n.offlineBanner, style: AppText.caption.copyWith(color: Colors.white))),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
