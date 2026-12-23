import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Courbe douce qui passe par tous les points, avec des tangentes horizontales.
Path smoothPath(List<Offset> points) {
  final path = Path()..moveTo(points.first.dx, points.first.dy);
  for (var i = 1; i < points.length; i++) {
    final a = points[i - 1];
    final b = points[i];
    final middle = (a.dx + b.dx) / 2;
    path.cubicTo(middle, a.dy, middle, b.dy, b.dx, b.dy);
  }
  return path;
}

/// Degrade de l'eau, de la surface ([top]) vers le fond ([bottom]).
Shader waterShader(double top, double bottom) => const LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [AppColors.waterTop, AppColors.waterMid, AppColors.waterDeep],
  stops: [0, 0.45, 1],
).createShader(Rect.fromLTRB(0, top, 1, math.max(bottom, top + 1)));

/// Vagues bleu nuit posees en bas d'un ecran ou d'une carte.
///
/// Le contenu ([child]) est place dans l'eau, par exemple un bouton blanc.
class WaterWaves extends StatefulWidget {
  const WaterWaves({super.key, required this.height, this.crest = 34, this.padding = EdgeInsets.zero, this.child});

  final double height;

  /// Distance entre le haut du widget et la surface de l'eau.
  final double crest;
  final EdgeInsetsGeometry padding;
  final Widget? child;

  @override
  State<WaterWaves> createState() => _WaterWavesState();
}

class _WaterWavesState extends State<WaterWaves> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: const Duration(seconds: 7));
  late final CurvedAnimation _swell = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Pas de mouvement si le telephone demande de reduire les animations.
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _swell.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final child = widget.child;
    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _WavesPainter(swell: _swell, crest: widget.crest),
          child: child == null ? null : Padding(padding: widget.padding, child: child),
        ),
      ),
    );
  }
}

class _WavesPainter extends CustomPainter {
  _WavesPainter({required this.swell, required this.crest}) : super(repaint: swell);

  final Animation<double> swell;
  final double crest;

  // Forme de la vague, dessinee pour un ecran large de 390.
  static const _x = [0.0, 65.0, 130.0, 195.0, 260.0, 325.0, 390.0];
  static const _y = [4.0, -3.0, 3.0, 7.0, 0.0, -5.0, 1.0];

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 390;
    final surface = [for (var i = 0; i < _x.length; i++) Offset(_x[i] * scale, crest + _y[i])];

    canvas.save();
    canvas.clipRect(Offset.zero & size);

    // Vague du fond : elle glisse de 14 px de chaque cote.
    final back = smoothPath([Offset(-30, crest), ...surface, Offset(size.width + 30, crest)])
      ..lineTo(size.width + 30, size.height + 9)
      ..lineTo(-30, size.height + 9)
      ..close();
    canvas.save();
    canvas.translate(-14 + 28 * swell.value, -9);
    canvas.drawPath(back, Paint()..color = AppColors.waterBack.withValues(alpha: 0.5));
    canvas.restore();

    // Eau, puis ligne claire a la surface.
    final line = smoothPath(surface);
    final water = Path.from(line)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(water, Paint()..shader = waterShader(crest, size.height));
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = AppColors.waterCrest,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_WavesPainter old) => old.crest != crest || old.swell != swell;
}
