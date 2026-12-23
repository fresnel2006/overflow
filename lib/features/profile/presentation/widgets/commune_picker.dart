import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/domain/commune.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../map/presentation/zone_providers.dart';

/// Liste des communes dans une carte, avec recherche et detection par GPS.
/// [header] defile avec la liste (titre de l'ecran), [bottomPadding] laisse la place au bouton du bas.
class CommunePicker extends ConsumerStatefulWidget {
  const CommunePicker({super.key, required this.selected, required this.onSelected, this.padding = const EdgeInsets.symmetric(horizontal: 20), this.header, this.bottomPadding = 16});

  final String? selected;
  final ValueChanged<Commune> onSelected;
  final EdgeInsetsGeometry padding;
  final Widget? header;
  final double bottomPadding;

  @override
  ConsumerState<CommunePicker> createState() => _CommunePickerState();
}

class _CommunePickerState extends ConsumerState<CommunePicker> {
  var _query = '';
  var _locating = false;

  Future<void> _locate(List<Commune> communes) async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _locating = true);
    try {
      final p = await ref.read(locationServiceProvider).current();
      final c = nearestCommune(p.lat, p.lon, communes);
      widget.onSelected(c);
      messenger.showSnackBar(SnackBar(content: Text(l.authZoneLocated(c.name))));
    } on LocationException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.reason == LocationFailure.unavailable ? l.mapLocationError : l.mapLocationDenied)));
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final communes = ref.watch(communesProvider);
    return AsyncValueView(
      value: communes,
      onRetry: () => ref.invalidate(communesProvider),
      data: (all) {
        final list = all.where((c) => _query.isEmpty || matchesQuery(c.name, _query)).toList();
        return CustomScrollView(
          slivers: [
            if (widget.header != null) SliverToBoxAdapter(child: widget.header),
            SliverPadding(
              padding: widget.padding,
              sliver: SliverList.list(
                children: [
                  TextField(
                    onChanged: (v) => setState(() => _query = v),
                    textInputAction: TextInputAction.search,
                    style: AppText.body.copyWith(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: l.authZoneSearchHint,
                      hintStyle: AppText.body.copyWith(fontSize: 13.5, color: AppColors.textMuted),
                      prefixIcon: const Padding(padding: EdgeInsets.only(left: 14, right: 12), child: Icon(LucideIcons.search, size: 19, color: AppColors.textSecondary)),
                      prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                      border: _searchBorder,
                      enabledBorder: _searchBorder,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: _locating ? null : () => _locate(all),
                      style: TextButton.styleFrom(minimumSize: const Size(48, 48), padding: const EdgeInsets.symmetric(horizontal: 4)),
                      icon: _locating
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(LucideIcons.locateFixed, size: 19),
                      label: Text(l.authZoneLocate, style: AppText.link),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (list.isEmpty)
                    EmptyView(message: l.mapNoResult, icon: LucideIcons.mapPin, compact: true)
                  else
                    DecoratedBox(
                      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppRadius.lg), boxShadow: AppShadows.card),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Column(
                            children: [
                              for (var i = 0; i < list.length; i++) ...[
                                if (i > 0) const CardDivider(),
                                _CommuneRow(commune: list[i], active: list[i].name == widget.selected, onTap: () => widget.onSelected(list[i])),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  SizedBox(height: widget.bottomPadding),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

const _searchBorder = OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16)), borderSide: BorderSide(color: AppColors.border));

class _CommuneRow extends StatelessWidget {
  const _CommuneRow({required this.commune, required this.active, required this.onTap});

  final Commune commune;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: active,
    child: Material(
      color: active ? AppColors.primarySoft : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          child: Row(
            children: [
              Icon(LucideIcons.mapPin, size: 20, color: active ? AppColors.primary : AppColors.textSecondary),
              const SizedBox(width: 14),
              Expanded(child: Text(commune.label, style: AppText.title.copyWith(fontWeight: active ? FontWeight.w700 : FontWeight.w500))),
              if (active) const Icon(LucideIcons.circleCheck, size: 22, color: AppColors.primary),
            ],
          ),
        ),
      ),
    ),
  );
}
