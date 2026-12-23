import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';

abstract final class AppRadius {
  static const sm = 10.0;
  static const md = 16.0;
  static const lg = 22.0;
  static const xl = 28.0;
  static const sheet = 30.0;
}

abstract final class AppShadows {
  static const card = [
    BoxShadow(color: Color(0x0D123E78), blurRadius: 2, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x33123E78), blurRadius: 25, offset: Offset(0, 14), spreadRadius: -14),
  ];
  static const soft = [BoxShadow(color: Color(0x1A123E78), blurRadius: 10, offset: Offset(0, 3))];

  /// Boutons et cartes poses sur une carte ou une photo.
  static const floating = [BoxShadow(color: Color(0x73081E3C), blurRadius: 16, offset: Offset(0, 8), spreadRadius: -6)];

  /// Grandes cartes avec de l'eau (situation, meteo, signalement).
  static const water = [BoxShadow(color: Color(0x8C12304D), blurRadius: 30, offset: Offset(0, 18), spreadRadius: -16)];
  static List<BoxShadow> button(Color c) => [BoxShadow(color: c.withValues(alpha: 0.55), blurRadius: 16, offset: const Offset(0, 10), spreadRadius: -8)];
}

/// Styles de texte (Poppins).
abstract final class AppText {
  static const family = 'Poppins';
  static const _tab = [FontFeature.tabularFigures()];

  static const display = TextStyle(fontFamily: family, fontSize: 32, fontWeight: FontWeight.w700, color: AppColors.textPrimary, height: 1.12, letterSpacing: -0.48);
  static const h1 = TextStyle(fontFamily: family, fontSize: 27, fontWeight: FontWeight.w700, color: AppColors.textPrimary, height: 1.2, letterSpacing: -0.4);
  static const h2 = TextStyle(fontFamily: family, fontSize: 21, fontWeight: FontWeight.w700, color: AppColors.textPrimary, height: 1.25, letterSpacing: -0.32);
  static const h3 = TextStyle(fontFamily: family, fontSize: 17.5, fontWeight: FontWeight.w700, color: AppColors.textPrimary, height: 1.3, letterSpacing: -0.26);
  static const title = TextStyle(fontFamily: family, fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary, height: 1.35);
  static const body = TextStyle(fontFamily: family, fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textPrimary, height: 1.55);
  static const bodyMuted = TextStyle(fontFamily: family, fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textSecondary, height: 1.5);
  static const caption = TextStyle(fontFamily: family, fontSize: 12.5, fontWeight: FontWeight.w400, color: AppColors.textSecondary, height: 1.4);
  static const label = TextStyle(fontFamily: family, fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textSecondary, height: 1.3);
  static const button = TextStyle(fontFamily: family, fontSize: 15.5, fontWeight: FontWeight.w600, height: 1.2);
  static const link = TextStyle(fontFamily: family, fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primary);
  static const value = TextStyle(fontFamily: family, fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary, fontFeatures: _tab, letterSpacing: -0.27);
}

abstract final class AppTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      onPrimary: Colors.white,
      secondary: AppColors.brand,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      error: AppColors.danger,
    );
    final base = ThemeData(useMaterial3: true, colorScheme: scheme, fontFamily: AppText.family);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      splashFactory: InkRipple.splashFactory,
      textTheme: base.textTheme.apply(bodyColor: AppColors.textPrimary, displayColor: AppColors.textPrimary, fontFamily: AppText.family),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        titleTextStyle: AppText.h2,
      ),
      dividerTheme: const DividerThemeData(color: AppColors.divider, thickness: 1, space: 1),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.textPrimary,
        contentTextStyle: AppText.body.copyWith(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 17),
        hintStyle: AppText.body.copyWith(color: AppColors.textMuted),
        labelStyle: AppText.body.copyWith(color: AppColors.textSecondary),
        floatingLabelStyle: WidgetStateTextStyle.resolveWith(
          (s) => AppText.label.copyWith(fontSize: 13, color: s.contains(WidgetState.error) ? AppColors.danger : (s.contains(WidgetState.focused) ? AppColors.primary : AppColors.textSecondary)),
        ),
        border: _outline(AppColors.border),
        enabledBorder: _outline(AppColors.border),
        focusedBorder: _outline(AppColors.primary, 1.6),
        errorBorder: _outline(AppColors.danger),
        focusedErrorBorder: _outline(AppColors.danger, 1.6),
        errorStyle: AppText.caption.copyWith(color: AppColors.danger),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        side: const BorderSide(color: AppColors.textMuted, width: 1.4),
        fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? AppColors.primary : Colors.transparent),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? AppColors.primary : AppColors.border),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.primary),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: Color(0xFFD5E1EE),
        dragHandleSize: Size(40, 5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet))),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
        titleTextStyle: AppText.h3,
        contentTextStyle: AppText.bodyMuted,
      ),
      textSelectionTheme: const TextSelectionThemeData(cursorColor: AppColors.primary, selectionHandleColor: AppColors.primary),
    );
  }

  static OutlineInputBorder _outline(Color c, [double w = 1]) =>
      OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c, width: w));
}
