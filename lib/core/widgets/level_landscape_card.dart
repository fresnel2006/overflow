import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../domain/severity.dart';
import '../l10n/l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'water_waves.dart';

/// Carte « Situation actuelle » : un paysage d'Abidjan ou l'eau monte jusqu'au niveau mesure.
///
/// Ciel bleu si tout va bien, dore en vigilance, rouge en danger, gris sans internet.
/// La courbe est celle des dernieres mesures ([history], en cm, de la plus ancienne a la plus recente).
class LevelLandscapeCard extends StatefulWidget {
  const LevelLandscapeCard({
    super.key,
    required this.levelCm,
    required this.severity,
    required this.trend,
    required this.title,
    required this.place,
    required this.updated,
    required this.thresholdCm,
    required this.thresholdLabel,
    required this.overline,
    this.history = const <double>[],
    this.offline = false,
    this.height = 192,
    this.action,
    this.onTap,
  });

  final double levelCm;
  final Severity severity;
  final Trend trend;

  /// Petite ligne au-dessus du titre.
  final String overline;
  final String title;

  /// Sous la mesure : "Lagune Ébrié, en augmentation" ou "11 cm au-dessus du seuil de danger".
  final String place;

  /// "Mis à jour 14:20".
  final String updated;

  /// Repere pose sur l'echelle : le prochain seuil, par exemple 160 et "Danger 160 cm".
  final double thresholdCm;
  final String thresholdLabel;
  final List<double> history;
  final bool offline;
  final double height;

  /// Bouton rond en bas a droite (ecouter les consignes, ouvrir l'alerte).
  final Widget? action;
  final VoidCallback? onTap;

  @override
  State<LevelLandscapeCard> createState() => _LevelLandscapeCardState();
}

class _LevelLandscapeCardState extends State<LevelLandscapeCard> with TickerProviderStateMixin {
  late final AnimationController _swellController = AnimationController(vsync: this, duration: const Duration(seconds: 7));
  late final AnimationController _riseController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
  late final CurvedAnimation _swell = CurvedAnimation(parent: _swellController, curve: Curves.easeInOut);
  late final CurvedAnimation _rise = CurvedAnimation(parent: _riseController, curve: Curves.easeOutCubic);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _swellController.stop();
      _riseController.value = 1;
      return;
    }
    if (!_swellController.isAnimating) _swellController.repeat(reverse: true);
    if (_riseController.isDismissed) _riseController.forward();
  }

  @override
  void dispose() {
    _swell.dispose();
    _rise.dispose();
    _swellController.dispose();
    _riseController.dispose();
    super.dispose();
  }

  TextStyle get _small => AppText.label.copyWith(fontSize: 12.5, color: _ink.withValues(alpha: 0.92));

  Color get _ink => !widget.offline && widget.severity == Severity.vigilance ? AppColors.waterDeep : Colors.white;

  (Color, Color) get _flag => switch (widget.severity) {
    Severity.normal => (AppColors.warning, AppColors.waterDeep),
    Severity.vigilance => (AppColors.danger, Colors.white),
    Severity.danger => (AppColors.alertRedDark, Colors.white),
  };

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(26);
    final (flag, flagText) = _flag;
    final action = widget.action;

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: Semantics(
        container: true,
        button: widget.onTap != null,
        label: context.l10n.levelCardSemantics(widget.overline, widget.title, widget.levelCm.round(), widget.thresholdLabel, widget.place, widget.updated),
        child: GestureDetector(
          onTap: widget.onTap,
          child: DecoratedBox(
            decoration: BoxDecoration(borderRadius: radius, boxShadow: AppShadows.water),
            child: ClipRRect(
              borderRadius: radius,
              child: SizedBox(
                height: widget.height,
                child: LayoutBuilder(
                  builder: (context, box) => Stack(
                    children: [
                      const Positioned.fill(child: ColoredBox(color: AppColors.waterDeep)),
                      ..._sky(box.maxWidth),
                      Positioned.fill(
                        child: RepaintBoundary(
                          child: CustomPaint(
                            painter: _LevelPainter(
                              swell: _swell,
                              rise: _rise,
                              level: widget.levelCm,
                              history: widget.history.length > 2 ? widget.history : _gentleCurve(widget.levelCm, widget.trend),
                              threshold: widget.thresholdCm,
                              label: widget.thresholdLabel,
                              ink: _ink,
                              flag: flag,
                              flagText: flagText,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 18,
                        right: 16,
                        top: 13,
                        child: ExcludeSemantics(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(child: Text(widget.overline, maxLines: 1, overflow: TextOverflow.ellipsis, style: _small)),
                                  const SizedBox(width: 10),
                                  Text(widget.updated, style: _small),
                                ],
                              ),
                              const SizedBox(height: 1),
                              // Le titre tient sur une ligne ; il retrecit un peu si la police du telephone est agrandie.
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(widget.title, maxLines: 1, style: AppText.h3.copyWith(fontSize: 18, height: 1.25, color: _ink)),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 18,
                        right: 16,
                        bottom: 14,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(child: ExcludeSemantics(child: _measure())),
                            if (action != null) ...[const SizedBox(width: 10), action],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _measure() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text.rich(
        TextSpan(
          text: '${widget.levelCm.round()}',
          style: const TextStyle(fontFamily: AppText.family, fontSize: 44, fontWeight: FontWeight.w700, height: 0.95, letterSpacing: -0.9, color: Colors.white),
          children: const [
            TextSpan(
              text: ' cm',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500, letterSpacing: 0),
            ),
          ],
        ),
      ),
      const SizedBox(height: 4),
      Text(widget.place, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.label.copyWith(color: Colors.white)),
    ],
  );

  /// La photo derriere l'eau, cadree comme sur la maquette (carte large de 350), et un voile derriere le titre.
  List<Widget> _sky(double width) {
    final calm = widget.offline || widget.severity == Severity.normal;
    final danger = widget.severity == Severity.danger;
    final (veil, stops) = calm
        ? (
            widget.offline
                ? const [Color(0xF73E526A), Color(0xE642566E), Color(0x00546A84)]
                : const [Color(0xF5105CBE), Color(0xE01260C2), Color(0x001C73D7)],
            const [0.0, 0.48, 1.0],
          )
        : (
            danger ? const [Color(0xFFD3222B), Color(0xF0D3222B), Color(0x00D3222B)] : const [Color(0xFFFBB62F), Color(0xF0FBB62F), Color(0x00FBB62F)],
            const [0.0, 0.46, 0.84],
          );

    final Widget photo;
    if (calm) {
      final plateau = Image.asset('assets/images/design/plateau_large.jpg', fit: BoxFit.cover, alignment: const Alignment(-0.2, -1), excludeFromSemantics: true);
      photo = Positioned(
        left: -30,
        top: -60,
        width: width + 60,
        height: 300,
        child: widget.offline
            ? ColorFiltered(
                colorFilter: const ColorFilter.matrix(<double>[
                  0.2126, 0.7152, 0.0722, 0, 0, //
                  0.2126, 0.7152, 0.0722, 0, 0, //
                  0.2126, 0.7152, 0.0722, 0, 0, //
                  0, 0, 0, 1, 0,
                ]),
                child: plateau,
              )
            : plateau,
      );
    } else {
      photo = Positioned(
        left: 0,
        right: 0,
        top: -width * (danger ? 180 : 184) / 350,
        child: Image.asset('assets/images/design/${danger ? 'baie_danger' : 'baie_vigilance'}.jpg', fit: BoxFit.fitWidth, excludeFromSemantics: true),
      );
    }

    return [
      photo,
      Positioned(
        left: 0,
        right: 0,
        top: 0,
        height: 112,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: veil, stops: stops),
          ),
        ),
      ),
    ];
  }
}

/// Courbe de secours quand les dernieres mesures ne sont pas encore chargees.
List<double> _gentleCurve(double level, Trend trend) {
  const steps = 12;
  final start = level *
      switch (trend) {
        Trend.rising => 0.55,
        Trend.falling => 1.25,
        Trend.stable => 0.92,
      };
  return [
    for (var i = 0; i <= steps; i++)
      i == steps ? level : start + (level - start) * math.pow(i / steps, 2.2) + math.sin(i / steps * math.pi * 3 + 0.6) * 4,
  ];
}

class _LevelPainter extends CustomPainter {
  _LevelPainter({
    required this.swell,
    required this.rise,
    required this.level,
    required this.history,
    required this.threshold,
    required this.label,
    required this.ink,
    required this.flag,
    required this.flagText,
  }) : super(repaint: Listenable.merge([swell, rise]));

  final Animation<double> swell;
  final Animation<double> rise;
  final double level;
  final List<double> history;
  final double threshold;
  final String label;
  final Color ink;
  final Color flag;
  final Color flagText;

  // 0 cm est a 60 px du bas, puis 0,36 px par cm.
  static const _bottom = 60.0;
  static const _scale = 0.36;

  // Au-dela, l'eau couvrirait le titre.
  static const _maxDrawn = 205.0;

  // La mesure est ecrite en blanc dans l'eau : meme a 0 cm, l'eau monte assez pour la couvrir.
  static const _minWater = 74.0;

  double _y(double cm, Size size) => size.height - (_bottom + _scale * cm.clamp(0, _maxDrawn));

  double _surface(double cm, Size size) => math.min(_y(cm, size), size.height - _minWater);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final t = rise.value;
    final step = w / (history.length - 1);
    final surface = [for (var i = 0; i < history.length; i++) Offset(i * step, _surface(history[i] * t, size))];
    final top = _surface(level * t, size);

    // Vague du fond.
    final back = smoothPath([Offset(-30, surface.first.dy), ...surface, Offset(w + 30, surface.last.dy)])
      ..lineTo(w + 30, size.height + 9)
      ..lineTo(-30, size.height + 9)
      ..close();
    canvas.save();
    canvas.translate(-14 + 28 * swell.value, -6);
    canvas.drawPath(back, Paint()..color = AppColors.waterVeil.withValues(alpha: 0.45));
    canvas.restore();

    // Eau et ligne de surface.
    final line = smoothPath(surface);
    final water = Path.from(line)
      ..lineTo(w, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(water, Paint()..shader = waterShader(top, size.height));
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = AppColors.waterCrest,
    );

    // Echelle : un trait tous les 40 cm.
    for (var cm = 0.0; cm <= 200; cm += 40) {
      final y = _y(cm, size);
      final color = y > top ? Colors.white : ink;
      canvas.drawLine(
        Offset(w - 8, y),
        Offset(w, y),
        Paint()
          ..color = color.withValues(alpha: 0.65)
          ..strokeWidth = 1.4,
      );
    }

    // Repere du seuil.
    final text = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(fontFamily: AppText.family, fontSize: 11.5, fontWeight: FontWeight.w600, height: 1, color: flagText),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final y = _y(threshold, size);
    final left = w - text.width - 24;
    final mark = Path()
      ..moveTo(left - 6, y)
      ..lineTo(left, y - 10)
      ..lineTo(w, y - 10)
      ..lineTo(w, y + 10)
      ..lineTo(left, y + 10)
      ..close();
    canvas.drawPath(mark, Paint()..color = flag);
    text.paint(canvas, Offset(left + 12, y - text.height / 2));
    text.dispose();
  }

  @override
  bool shouldRepaint(_LevelPainter old) => old.level != level || old.history != history || old.threshold != threshold || old.label != label || old.ink != ink || old.flag != flag;
}
