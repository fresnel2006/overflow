import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/domain/commune.dart';
import '../../../core/domain/severity.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/headers.dart';
import '../../../core/widgets/pill_chips.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/presentation/auth_providers.dart';
import 'station_providers.dart';
import 'widgets/station_row.dart';

/// Toutes les stations de mesure ("Voir toutes les stations" depuis l'accueil).
class StationsScreen extends ConsumerStatefulWidget {
  const StationsScreen({super.key});

  @override
  ConsumerState<StationsScreen> createState() => _StationsScreenState();
}

class _StationsScreenState extends ConsumerState<StationsScreen> {
  var _query = '';
  var _mine = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final commune = ref.watch(userCommuneProvider);
    final stations = ref.watch(stationsProvider);

    const none = OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(52)), borderSide: BorderSide.none);
    return SkyBackground(
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            PageHeader(title: l.stationsTitle),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: DecoratedBox(
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(52), boxShadow: AppShadows.soft),
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  textInputAction: TextInputAction.search,
                  style: AppText.body.copyWith(fontSize: 14),
                  decoration: InputDecoration(
                    hintText: l.stationsSearchHint,
                    hintStyle: AppText.body.copyWith(fontSize: 13.5, color: AppColors.textMuted),
                    prefixIcon: const Padding(padding: EdgeInsets.only(left: 14, right: 12), child: Icon(LucideIcons.search, size: 19, color: AppColors.textSecondary)),
                    prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                    contentPadding: const EdgeInsets.symmetric(vertical: 15),
                    border: none,
                    enabledBorder: none,
                    focusedBorder: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(52)), borderSide: BorderSide(color: AppColors.primary)),
                  ),
                ),
              ),
            ),
            PillChips<bool>(items: [(false, l.stationsFilterAll), (true, l.stationsFilterMyZone)], selected: _mine, onSelected: (v) => setState(() => _mine = v)),
            Expanded(
              child: AsyncValueView(
                value: stations,
                onRetry: () => ref.invalidate(stationsProvider),
                data: (all) {
                  final list = all
                      .where((s) => !_mine || s.commune == commune)
                      .where((s) => _query.isEmpty || matchesQuery('${s.name} ${s.commune} ${s.place}', _query))
                      .toList()
                    ..sort((a, b) => b.levelCm.compareTo(a.levelCm));
                  if (list.isEmpty) return EmptyView(message: l.stationsEmpty, icon: LucideIcons.radar);
                  // Groupes par gravite : danger, vigilance, puis niveau normal.
                  final groups = [
                    (l.stationsGroupDanger, list.where((s) => s.severity == Severity.danger).toList()),
                    (l.stationsGroupVigilance, list.where((s) => s.severity == Severity.vigilance).toList()),
                    (l.stationsGroupNormal, list.where((s) => s.severity == Severity.normal).toList()),
                  ].where((g) => g.$2.isNotEmpty);
                  final latest = list.map((s) => s.updatedAt).reduce((a, b) => a.isAfter(b) ? a : b);
                  return RefreshIndicator(
                    onRefresh: () async => ref.invalidate(stationsProvider),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                      children: [
                        for (final (label, items) in groups) ...[
                          GroupLabel(label),
                          AppCard(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Column(
                              children: [
                                for (final (i, st) in items.indexed) ...[
                                  if (i > 0) const CardDivider(),
                                  StationRow(station: st, showCommune: true, onTap: () => context.push(Routes.station(st.id))),
                                ],
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        Text(l.stationsAllMeasuredAt(Fmt.time(latest)), textAlign: TextAlign.center, style: AppText.bodyMuted.copyWith(fontSize: 13)),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
