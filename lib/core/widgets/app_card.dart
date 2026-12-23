import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Carte blanche arrondie avec ombre douce, cliquable si [onTap] est fourni.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.onTap, this.padding = const EdgeInsets.all(16), this.radius = AppRadius.lg, this.color = AppColors.surface, this.border});

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color color;
  final BoxBorder? border;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: r, boxShadow: AppShadows.card, border: border),
      child: Material(
        color: color,
        borderRadius: r,
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
      ),
    );
  }
}

/// Carre arrondi ou cercle colore contenant une icone (listes d'alertes, conseils, menu).
class IconTile extends StatelessWidget {
  const IconTile({super.key, required this.icon, required this.color, required this.background, this.size = 46, this.radius = 15, this.iconSize, this.circle = false});

  /// Cercle : listes d'alertes, du profil et des parametres.
  const IconTile.circle({super.key, required this.icon, required this.color, required this.background, this.size = 50, this.iconSize}) : radius = 0, circle = true;

  final IconData icon;
  final Color color;
  final Color background;
  final double size;
  final double radius;
  final double? iconSize;
  final bool circle;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: background, shape: circle ? BoxShape.circle : BoxShape.rectangle, borderRadius: circle ? null : BorderRadius.circular(radius)),
    child: Icon(icon, color: color, size: iconSize ?? size * 0.46),
  );
}

/// Titre de section ("Niveau d'eau en temps reel", "Statut de ma zone").
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing, this.padding = const EdgeInsets.fromLTRB(0, 26, 0, 14)});

  final String text;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Row(
      children: [
        Expanded(child: Text(text, style: AppText.h3.copyWith(fontSize: 19))),
        ?trailing,
      ],
    ),
  );
}

/// Petit titre gris au-dessus d'un groupe ("20 decembre", "En danger").
class GroupLabel extends StatelessWidget {
  const GroupLabel(this.text, {super.key, this.padding = const EdgeInsets.fromLTRB(4, 20, 4, 9)});
  final String text;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Text(text, style: AppText.label.copyWith(fontSize: 13.5, fontWeight: FontWeight.w600)),
  );
}

/// Separateur fin entre deux lignes d'une carte.
class CardDivider extends StatelessWidget {
  const CardDivider({super.key, this.indent = 16});
  final double indent;

  @override
  Widget build(BuildContext context) => Container(height: 1, margin: EdgeInsets.symmetric(horizontal: indent), color: AppColors.divider);
}
