import 'package:flutter/material.dart';

/// Couleurs relevees sur les maquettes Overflow.
abstract final class AppColors {
  // Marque
  static const brand = Color(0xFF1B72CC); // logo et nom de l'application
  static const brandSoft = Color(0xFFE2EEFE);
  static const primary = Color(0xFF0B5ED7); // boutons et elements actifs de l'application
  static const primaryDark = Color(0xFF0A4FB8);
  static const primarySoft = Color(0xFFE2EEFE);
  static const heroStart = Color(0xFF2272E4);
  static const heroEnd = Color(0xFF0A55C8);

  // Surfaces
  static const background = Color(0xFFF2F7FD);
  static const surface = Colors.white;
  static const surfaceMuted = Color(0xFFF0F6FD);
  static const border = Color(0xFFDDE7F2);
  static const divider = Color(0xFFE8EFF7);

  // Textes
  static const textPrimary = Color(0xFF0F172A);
  static const textSecondary = Color(0xFF55667E);
  static const textMuted = Color(0xFF64748B);

  // Statuts
  static const success = Color(0xFF16A34A);
  static const successSoft = Color(0xFFDCFCE7);
  static const warning = Color(0xFFF2B01E);
  static const warningText = Color(0xFF8A5A00);
  static const warningSoft = Color(0xFFFEF3C7);
  static const danger = Color(0xFFDC2626);
  static const dangerSoft = Color(0xFFFEE2E2);

  // Ecran d'alerte
  static const alertRed = Color(0xFFDC2626);
  static const alertRedDark = Color(0xFF8E0F1A);

  // Carte
  static const riskHigh = Color(0xFFE5343D);
  static const riskMedium = Color(0xFFF2B01E);
  static const riskLow = Color(0xFF2E86EC);

  // Textes colores, assez fonces pour se lire sur leur fond clair
  static const successText = Color(0xFF12803B);
  static const dangerText = Color(0xFFB4161F);

  // Boutons : leger degrade vertical
  static const primaryButton = [Color(0xFF2273EC), Color(0xFF0A55C8)];
  static const brandButton = [Color(0xFF2683DC), Color(0xFF1560B6)];
  static const dangerButton = [Color(0xFFE53B40), Color(0xFFC31B25)];

  // Ciel
  static const sky = [Color(0xFF1560B6), Color(0xFF2A7CD2), Color(0xFF5AAEF0)]; // ecrans bleus, arrets 0 / 0,58 / 1
  static const pageSky = Color(0xFFDCEBFC); // haut des pages claires, fondu vers le fond

  // Eau
  static const waterTop = Color(0xFF2E5678);
  static const waterMid = Color(0xFF1A3A5C);
  static const waterDeep = Color(0xFF12304D);
  static const waterCrest = Color(0xFFB2D6EA);
  static const waterBack = Color(0xFF578FB0);
  static const waterVeil = Color(0xFF7FB1D0);
}
