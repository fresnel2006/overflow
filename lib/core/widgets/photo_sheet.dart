import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import 'buttons.dart';

/// Page "photo en haut, feuille blanche arrondie qui la recouvre" (article, kit, suivi de signalement).
/// Le bouton retour rond reste en haut a gauche.
class PhotoSheetPage extends StatelessWidget {
  const PhotoSheetPage({super.key, required this.photo, required this.child, required this.fallback, this.photoHeight = 316, this.overlap = 30});

  final Widget photo;
  final Widget child;

  /// Route ouverte par le bouton retour quand il n'y a rien a depiler.
  final String fallback;
  final double photoHeight;
  final double overlap;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ColoredBox(
        color: AppColors.surface,
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Stack(
                children: [
                  SizedBox(height: photoHeight, width: double.infinity, child: photo),
                  Padding(
                    padding: EdgeInsets.only(top: photoHeight - overlap),
                    child: DecoratedBox(
                      decoration: const BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
                      child: child,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 20,
              top: top + 22,
              child: CircleIconButton(
                icon: LucideIcons.arrowLeft,
                size: 46,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => context.canPop() ? context.pop() : context.go(fallback),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
