import 'package:flutter/material.dart';

import '../../../core/domain/severity.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/severity_style.dart';

/// Epingle coloree, cernee de blanc, avec un point blanc au centre (44 x 50).
class MapPinPainter extends CustomPainter {
  const MapPinPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final r = w * 0.36;
    final c = Offset(w / 2, r + 3);
    final tip = Offset(w / 2, size.height - 2);
    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..cubicTo(c.dx - r * 0.55, tip.dy - r * 0.9, c.dx - r, c.dy + r * 0.75, c.dx - r, c.dy)
      ..arcToPoint(Offset(c.dx + r, c.dy), radius: Radius.circular(r))
      ..cubicTo(c.dx + r, c.dy + r * 0.75, c.dx + r * 0.55, tip.dy - r * 0.9, tip.dx, tip.dy)
      ..close();
    canvas.drawShadow(path, const Color(0xFF081E3C), 3, false);
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = Colors.white,
    );
    canvas.drawCircle(c, r * 0.38, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(MapPinPainter old) => old.color != color;
}

/// Position de l'utilisateur : point bleu cerne de blanc, avec un halo.
class MyLocationDot extends StatelessWidget {
  const MyLocationDot({super.key});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppColors.primary,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 3),
      boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.4), blurRadius: 10, spreadRadius: 4)],
    ),
  );
}

/// Etiquette de niveau posee sur une zone inondee ("112 cm"), avec son point dessous.
/// A placer dans un Marker de 80 x 46 centre sur la zone.
class LevelTag extends StatelessWidget {
  const LevelTag({super.key, required this.label, required this.severity});
  final String label;
  final Severity severity;

  @override
  Widget build(BuildContext context) {
    final danger = severity == Severity.danger;
    final bg = danger ? AppColors.danger : const Color(0xFFF7C14A);
    final fg = danger ? Colors.white : const Color(0xFF4A3300);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: const [BoxShadow(color: Color(0x40081E3C), blurRadius: 6, offset: Offset(0, 2))],
          ),
          child: Text(label, maxLines: 1, style: AppText.caption.copyWith(fontSize: 11.5, fontWeight: FontWeight.w700, color: fg)),
        ),
        const SizedBox(height: 4),
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: severity.color, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
        ),
      ],
    );
  }
}
