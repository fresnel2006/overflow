import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/severity_style.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/badges.dart';
import '../../../../core/widgets/level_gauge.dart';
import '../../domain/station.dart';

/// Ligne "jauge / Banco / Mis a jour 14:20 / 68 cm et tendance / Normal" (accueil, stations, fiche d'une zone).
class StationRow extends StatelessWidget {
  const StationRow({super.key, required this.station, this.onTap, this.showCommune = false});

  final Station station;
  final VoidCallback? onTap;

  /// Sous le nom : la commune (liste des stations) plutot que l'heure de la mesure.
  final bool showCommune;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            LevelGauge(levelCm: station.levelCm, dangerCm: station.dangerCm, severity: station.severity),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(station.name, style: AppText.title.copyWith(fontSize: 15.5)),
                  const SizedBox(height: 1),
                  Text(showCommune ? station.commune : l.commonUpdatedAt(Fmt.time(station.updatedAt)), style: AppText.caption.copyWith(fontSize: 12.5)),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Text(Fmt.cm(station.levelCm), key: ValueKey(station.levelCm), style: AppText.value.copyWith(fontSize: 18.5, height: 1.35)),
                    ),
                    const SizedBox(width: 5),
                    Icon(station.trend.icon, size: 16, color: AppColors.textSecondary),
                  ],
                ),
                const SizedBox(height: 4),
                SeverityBadge(station.severity),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
