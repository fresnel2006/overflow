import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/station.dart';

/// Courbe du niveau d'eau en aire pleine (couleur de l'eau), avec les seuils nommes
/// et le point de la mesure actuelle.
class LevelChart extends StatelessWidget {
  const LevelChart({super.key, required this.readings, required this.vigilanceCm, required this.dangerCm, this.height = 230});

  final List<WaterReading> readings;
  final double vigilanceCm;
  final double dangerCm;
  final double height;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final last = readings.isEmpty ? null : readings.last;
    final scale = MediaQuery.textScalerOf(context);
    return Semantics(
      label: last == null ? null : l.stationChartSemantics(last.levelCm.round()),
      excludeSemantics: true,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _ChartPainter(
            data: readings,
            vigilance: vigilanceCm,
            danger: dangerCm,
            dangerLabel: l.homeThresholdDanger(dangerCm.round()),
            vigilanceLabel: l.stationVigilanceLabel(vigilanceCm.round()),
            nowLabel: l.stationChartNow,
            scaler: scale,
          ),
        ),
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  _ChartPainter({
    required this.data,
    required this.vigilance,
    required this.danger,
    required this.dangerLabel,
    required this.vigilanceLabel,
    required this.nowLabel,
    required this.scaler,
  });

  final List<WaterReading> data;
  final double vigilance;
  final double danger;
  final String dangerLabel;
  final String vigilanceLabel;
  final String nowLabel;
  final TextScaler scaler;

  @override
  void paint(Canvas canvas, Size size) {
    if (data.length < 2) return;
    final axis = AppText.caption.copyWith(fontSize: 12, color: AppColors.textSecondary);
    final axisHeight = scaler.scale(12) * 1.4 + 18;
    // La mesure actuelle est un peu en retrait du bord droit pour garder son libelle lisible.
    final chart = Rect.fromLTRB(0, 18, size.width - 22, size.height - axisHeight);
    final maxV = math.max(danger * 1.22, data.map((r) => r.levelCm).reduce(math.max) * 1.1);
    final t0 = data.first.time.millisecondsSinceEpoch.toDouble();
    final t1 = data.last.time.millisecondsSinceEpoch.toDouble();
    Offset pt(WaterReading r) => Offset(
      chart.left + (r.time.millisecondsSinceEpoch - t0) / math.max(1, t1 - t0) * chart.width,
      chart.bottom - (r.levelCm / maxV) * chart.height,
    );
    double y(double v) => chart.bottom - v / maxV * chart.height;

    // Aire pleine et liseré clair a la surface.
    final line = Path()..moveTo(chart.left, pt(data.first).dy);
    for (var i = 1; i < data.length; i++) {
      final a = pt(data[i - 1]);
      final b = pt(data[i]);
      final mid = (a.dx + b.dx) / 2;
      line.cubicTo(mid, a.dy, mid, b.dy, b.dx, b.dy);
    }
    final end = pt(data.last);
    final area = Path.from(line)
      ..lineTo(end.dx, chart.bottom)
      ..lineTo(chart.left, chart.bottom)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [AppColors.waterTop, AppColors.waterDeep]).createShader(chart),
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = AppColors.waterVeil
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );

    // A droite de la mesure actuelle : zone claire, sans prevision inventee.
    canvas.drawRect(Rect.fromLTRB(end.dx, chart.top - 18, size.width, chart.bottom), Paint()..color = AppColors.primarySoft.withValues(alpha: 0.5));
    canvas.drawLine(Offset(end.dx, end.dy), Offset(end.dx, chart.bottom), Paint()..color = AppColors.waterVeil..strokeWidth = 1.5);

    // Seuils en pointilles, avec leur nom au-dessus de la ligne.
    void threshold(double v, Color line, Color text, String label) {
      final yy = y(v);
      final p = Paint()
        ..color = line
        ..strokeWidth = 1.6;
      for (var x = 0.0; x < size.width; x += 9) {
        canvas.drawLine(Offset(x, yy), Offset(math.min(x + 5, size.width), yy), p);
      }
      _text(canvas, label, Offset(16, yy - scaler.scale(12.5) * 1.3 - 3), AppText.label.copyWith(fontSize: 12.5, fontWeight: FontWeight.w600, color: text), width: size.width - 32);
    }

    threshold(danger, AppColors.danger, AppColors.dangerText, dangerLabel);
    threshold(vigilance, AppColors.warning, AppColors.warningText, vigilanceLabel);

    // Point de la mesure actuelle.
    canvas.drawCircle(end, 8, Paint()..color = Colors.white);
    canvas.drawCircle(end, 5.5, Paint()..color = AppColors.primary);

    // Heures : quatre reperes puis "Maint." sous la mesure actuelle.
    final ty = chart.bottom + 9;
    for (var i = 0; i < 4; i++) {
      final r = data[((data.length - 1) * i / 4).round()];
      final x = pt(r).dx;
      _text(canvas, Fmt.hour(r.time), Offset(math.max(4, x - 24), ty), axis, width: 48, align: i == 0 ? TextAlign.left : TextAlign.center, left: i == 0 ? 18 : null);
    }
    _text(canvas, nowLabel, Offset(end.dx - 28, ty), axis, width: 56, align: TextAlign.center);
  }

  void _text(Canvas c, String s, Offset o, TextStyle style, {required double width, TextAlign align = TextAlign.left, double? left}) {
    final tp = TextPainter(text: TextSpan(text: s, style: style), textAlign: align, textDirection: TextDirection.ltr, textScaler: scaler, maxLines: 1, ellipsis: '…')
      ..layout(minWidth: width, maxWidth: width);
    tp.paint(c, left == null ? o : Offset(left, o.dy));
  }

  @override
  bool shouldRepaint(_ChartPainter old) => old.data != data || old.vigilance != vigilance || old.danger != danger || old.scaler != scaler;
}
