import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Rangee de filtres en pilules (Tous, Ma zone, Inondations, Conseils).
class PillChips<T> extends StatelessWidget {
  const PillChips({super.key, required this.items, required this.selected, required this.onSelected, this.padding = const EdgeInsets.fromLTRB(20, 2, 20, 6), this.scrollable = true});

  final List<(T, String)> items;
  final T selected;
  final ValueChanged<T> onSelected;
  final EdgeInsetsGeometry padding;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final chips = [
      for (final (value, label) in items)
        Padding(
          padding: const EdgeInsets.only(right: 7),
          child: _Chip(label: label, active: value == selected, onTap: () => onSelected(value)),
        ),
    ];
    if (!scrollable) return Padding(padding: padding, child: Wrap(runSpacing: 8, children: chips));
    // Assez haut pour l'ombre des pilules et une police agrandie.
    // Toujours cale a gauche, meme quand les pilules tiennent sur une ligne.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: padding,
        clipBehavior: Clip.none,
        child: Row(children: chips),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.active, required this.onTap});
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: active,
    button: true,
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(42),
        color: active ? null : AppColors.surface,
        gradient: active ? const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: AppColors.primaryButton) : null,
        boxShadow: AppShadows.soft,
      ),
      child: Material(
        type: MaterialType.transparency,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 42),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  style: AppText.label.copyWith(fontSize: 13.5, color: active ? Colors.white : AppColors.textPrimary, fontWeight: active ? FontWeight.w600 : FontWeight.w500),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
