import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../domain/severity.dart';
import '../theme/app_colors.dart';

/// Petite jauge remplie d'eau, a gauche du nom de chaque station. Le trait marque le seuil de danger.
class LevelGauge extends StatelessWidget {
  const LevelGauge({super.key, required this.levelCm, required this.dangerCm, required this.severity, this.width = 20, this.height = 44});

  final double levelCm;
  final double dangerCm;
  final Severity severity;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    // La valeur et le statut sont deja ecrits a cote.
    child: TweenAnimationBuilder<double>(
      tween: Tween<double>(end: levelCm),
      duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => CustomPaint(size: Size(width, height), painter: _GaugePainter(value, dangerCm, severity)),
    ),
  );
}

class _GaugePainter extends CustomPainter {
  _GaugePainter(this.level, this.danger, this.severity);

  final double level;
  final double danger;
  final Severity severity;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final water = switch (severity) {
      Severity.normal => AppColors.primaryButton.first,
      Severity.vigilance => AppColors.warning,
      Severity.danger => AppColors.danger,
    };

    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(w / 2)));
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.primarySoft);
    final top = h - math.min(h, level / (danger * 1.2) * h);
    final path = Path()
      ..moveTo(0, top + 1.5)
      ..quadraticBezierTo(w / 4, top - 2, w / 2, top + 1)
      ..quadraticBezierTo(w * 3 / 4, top + 4, w, top)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(path, Paint()..color = water);
    canvas.restore();

    final mark = h - h / 1.2;
    canvas.drawLine(
      Offset(w - 6, mark),
      Offset(w, mark),
      Paint()
        ..color = AppColors.textPrimary.withValues(alpha: 0.55)
        ..strokeWidth = 1.6,
    );
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.level != level || old.danger != danger || old.severity != severity;
}
