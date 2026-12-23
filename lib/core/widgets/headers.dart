import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'buttons.dart';

/// Goutte Overflow (logo sans fond).
class OverflowLogo extends StatelessWidget {
  const OverflowLogo({super.key, this.size = 28});
  final double size;

  // Goutte haute definition sans marge : elle occupe ~77 % de la hauteur, comme l'ancien logo.
  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: Center(
      child: Image.asset('assets/images/overflow_goutte_hd.png', height: size * 0.77, cacheHeight: (size * 0.77 * MediaQuery.devicePixelRatioOf(context)).round(), fit: BoxFit.contain, filterQuality: FilterQuality.medium, semanticLabel: 'Overflow'),
    ),
  );
}

/// Logo + "OverFlow" en bleu (en-tete des ecrans d'authentification et de l'accueil).
class BrandWordmark extends StatelessWidget {
  const BrandWordmark({super.key, this.logoSize = 26, this.fontSize = 18, this.color = AppColors.brand, this.text});

  final double logoSize;
  final double fontSize;
  final Color color;
  final String? text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      OverflowLogo(size: logoSize),
      const SizedBox(width: 5),
      Flexible(child: Text(text ?? context.l10n.appName, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.h2.copyWith(fontSize: fontSize, fontWeight: FontWeight.w700, color: color, letterSpacing: -0.3))),
    ],
  );
}

/// Retour arriere : pop si possible, sinon [fallback].
void goBack(BuildContext context, {String fallback = '/home'}) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(fallback);
  }
}

/// En-tete "<- Titre" des pages secondaires (Sensibilisation, Meteo, Signaler un probleme...).
class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, this.onBack, this.showBack = true, this.trailing, this.fallback = '/home', this.subtitle, this.backIcon = LucideIcons.arrowLeft});

  final String title;
  final VoidCallback? onBack;
  final bool showBack;
  final Widget? trailing;
  final String fallback;

  /// Ligne sous le titre (lieu d'une station, mode hors ligne de l'assistant).
  final Widget? subtitle;
  final IconData backIcon;

  @override
  Widget build(BuildContext context) {
    final size = title.length >= 24 ? 20.0 : 22.0;
    return Padding(
      padding: EdgeInsets.fromLTRB(showBack ? 12 : 20, 24, 12, 14),
      child: Row(
        crossAxisAlignment: subtitle == null ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: [
          if (showBack) CircleIconButton(icon: backIcon, tooltip: context.l10n.commonBack, onPressed: onBack ?? () => goBack(context, fallback: fallback)),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(left: showBack ? 14 : 0, top: subtitle == null ? 0 : 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: AppText.h2.copyWith(fontSize: size, height: 1.25)),
                  if (subtitle != null) ...[const SizedBox(height: 4), subtitle!],
                ],
              ),
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}

/// Haut des pages claires : un ciel bleu tres pale qui se fond dans le fond de page.
/// A placer en premier enfant d'un [Stack] qui couvre la page.
class PageSky extends StatelessWidget {
  const PageSky({super.key, this.height = 300});
  final double height;

  @override
  Widget build(BuildContext context) => Positioned(
    left: 0,
    right: 0,
    top: 0,
    height: height + MediaQuery.paddingOf(context).top,
    child: const IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [AppColors.pageSky, Color(0x00DCEBFC)]),
        ),
      ),
    ),
  );
}

/// Page claire avec son ciel : [child] est pose par-dessus le degrade.
class SkyBackground extends StatelessWidget {
  const SkyBackground({super.key, required this.child, this.height = 300});
  final Widget child;
  final double height;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      PageSky(height: height),
      Positioned.fill(child: child),
    ],
  );
}

/// En-tete des ecrans d'authentification : bouton retour rond + logo centre.
class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key, this.onBack, this.showBack = true});
  final VoidCallback? onBack;
  final bool showBack;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 56,
    child: Stack(
      alignment: Alignment.center,
      children: [
        if (showBack)
          Align(
            alignment: Alignment.centerLeft,
            child: CircleIconButton(icon: LucideIcons.arrowLeft, tooltip: context.l10n.commonBack, size: 46, onPressed: onBack ?? () => goBack(context, fallback: '/welcome')),
          ),
        Align(alignment: showBack ? Alignment.center : Alignment.centerLeft, child: const BrandWordmark(logoSize: 32, fontSize: 19)),
      ],
    ),
  );
}
