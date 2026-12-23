import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/domain/severity.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/severity_style.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/headers.dart';
import '../../../core/widgets/state_views.dart';
import '../../emergency/presentation/emergency_sheet.dart';
import '../../water_levels/presentation/station_providers.dart';
import '../data/alert_repositories.dart';
import '../domain/flood_alert.dart';
import 'alert_providers.dart';
import 'alert_style.dart';

const _navy = Color(0xFF12304D);
const _mist = Color(0xFFB2D6EA);

/// Ecran d'alerte plein ecran (maquette 18) : photo teintee en haut, l'eau monte dessus,
/// puis le niveau, les consignes et les actions sur fond d'eau.
class AlertDetailScreen extends ConsumerWidget {
  const AlertDetailScreen({super.key, required this.alertId});
  final String alertId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alert = ref.watch(alertByIdProvider(alertId));
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _navy,
        body: alert.when(
          skipLoadingOnRefresh: true,
          loading: () => const Center(child: CircularProgressIndicator(color: Colors.white)),
          error: (e, _) => SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(padding: const EdgeInsets.fromLTRB(20, 20, 20, 0), child: _CloseButton(onClose: () => goBack(context, fallback: Routes.alerts))),
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppRadius.xl)),
                    child: ErrorView(error: e, onRetry: () => ref.invalidate(alertByIdProvider(alertId))),
                  ),
                ),
              ],
            ),
          ),
          data: (a) => _Content(alert: a),
        ),
      ),
    );
  }
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.onClose});
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => CircleIconButton(
    icon: LucideIcons.x,
    size: 46,
    tooltip: context.l10n.commonClose,
    iconColor: Colors.white,
    background: Colors.white.withValues(alpha: 0.2),
    shadow: false,
    onPressed: onClose,
  );
}

class _Content extends ConsumerWidget {
  const _Content({required this.alert});
  final FloodAlert alert;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final station = alert.stationId == null ? null : ref.watch(stationByIdProvider(alert.stationId!)).value;
    final level = station?.levelCm ?? alert.levelCm;
    final trend = station?.trend ?? alert.trend;
    final instructions = alert.instructions.isEmpty && alert.kind == AlertKind.flood ? defaultInstructions : alert.instructions;
    final live = alert.active && alert.kind != AlertKind.ended;
    final threshold = station == null
        ? null
        : alert.severity == Severity.vigilance
        ? l.alertVigilanceAt(station.vigilanceCm.round())
        : l.alertDangerAt(station.dangerCm.round());

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Haut : photo teintee, titre, puis la surface de l'eau qui monte vers la droite.
          Stack(
            children: [
              Positioned.fill(child: _HeaderPhoto(kind: alert.kind)),
              Positioned(left: 0, right: 0, bottom: -1, height: 70, child: const CustomPaint(painter: _RisingWaterPainter())),
              Padding(
                padding: EdgeInsets.fromLTRB(20, top + 20, 20, 116),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(alignment: Alignment.centerLeft, child: _CloseButton(onClose: () => goBack(context, fallback: Routes.alerts))),
                    const SizedBox(height: 38),
                    Center(child: _AlertBadge(kind: alert.kind)),
                    const SizedBox(height: 60),
                    Text(alert.kind.screenTitle(l), textAlign: TextAlign.center, style: AppText.h1.copyWith(color: Colors.white, fontSize: 31, height: 1.2)),
                    const SizedBox(height: 4),
                    Text(alert.location, textAlign: TextAlign.center, style: AppText.title.copyWith(color: Colors.white, fontSize: 17, height: 1.55)),
                    const SizedBox(height: 2),
                    Text(l.alertIssuedOn(Fmt.date(alert.createdAt), Fmt.time(alert.createdAt)), textAlign: TextAlign.center, style: AppText.caption.copyWith(color: Colors.white, fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
          // Bas : fond d'eau en degrade.
          DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [AppColors.waterTop, AppColors.waterMid, _navy], stops: [0, 0.3, 0.75]),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 10, 20, 12 + bottom),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (level != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(l.alertLevel, style: AppText.label.copyWith(color: _mist, fontSize: 13)),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text.rich(
                                    TextSpan(
                                      text: '${level.round()}',
                                      children: [TextSpan(text: ' cm', style: AppText.title.copyWith(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w500))],
                                    ),
                                    style: AppText.display.copyWith(color: Colors.white, fontSize: 62, height: 1),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(trend.icon, size: 19, color: Colors.white),
                                    const SizedBox(width: 6),
                                    Flexible(child: Text(trend.label(l), style: AppText.label.copyWith(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600))),
                                  ],
                                ),
                                if (threshold != null) ...[
                                  const SizedBox(height: 3),
                                  Text(threshold, textAlign: TextAlign.right, style: AppText.caption.copyWith(color: _mist, fontSize: 12.5)),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (alert.message != null) ...[
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Text(alert.message!, style: AppText.body.copyWith(color: Colors.white, fontSize: 14.5, height: 1.55)),
                    ),
                  ],
                  if (instructions.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    _Instructions(instructions: instructions, kind: alert.kind),
                  ],
                  const SizedBox(height: 16),
                  if (live) ...[
                    PrimaryButton(
                      label: l.emergencyCallButton,
                      icon: LucideIcons.phoneCall,
                      color: AppColors.danger,
                      onPressed: () => showEmergencySheet(context, alertId: alert.id),
                    ),
                    const SizedBox(height: 10),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: OutlinePillButton(
                          label: l.alertListen,
                          leading: const Icon(LucideIcons.volume2, size: 19, color: AppColors.primary),
                          onPressed: () => context.push(Routes.guide),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinePillButton(
                          label: l.alertSeeMap,
                          leading: const Icon(LucideIcons.map, size: 19, color: AppColors.primary),
                          onPressed: () => context.go(Routes.mapFocus(station: alert.stationId, zone: alert.stationId == null ? alert.commune : null)),
                        ),
                      ),
                    ],
                  ),
                  if (live) ...[
                    const SizedBox(height: 16),
                    _StreetQuestion(alertId: alert.id),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _LightLink(icon: LucideIcons.sparkles, label: l.alertUnderstand, onTap: () => context.push(Routes.assistant(alertId: alert.id))),
                      ),
                      if (alert.stationId != null) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: _LightLink(icon: LucideIcons.gauge, label: l.alertSeeStation, onTap: () => context.push(Routes.station(alert.stationId!))),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Photo de la baie teintee selon le type d'alerte (rouge, orange) ; vert pour une fin d'alerte.
class _HeaderPhoto extends StatelessWidget {
  const _HeaderPhoto({required this.kind});
  final AlertKind kind;

  @override
  Widget build(BuildContext context) {
    final asset = switch (kind) {
      AlertKind.flood => 'assets/images/design/baie_danger.jpg',
      AlertKind.warning => 'assets/images/design/baie_vigilance.jpg',
      AlertKind.ended => 'assets/images/design/plateau_large.jpg',
    };
    final photo = Image.asset(
      asset,
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      cacheWidth: (MediaQuery.sizeOf(context).width * MediaQuery.devicePixelRatioOf(context)).round(),
      excludeFromSemantics: true,
    );
    if (kind != AlertKind.ended) return photo;
    return Stack(
      fit: StackFit.expand,
      children: [
        photo,
        ColoredBox(color: AppColors.success.withValues(alpha: 0.72)),
      ],
    );
  }
}

/// Pictogramme dans un cercle blanc entoure de deux halos.
class _AlertBadge extends StatelessWidget {
  const _AlertBadge({required this.kind});
  final AlertKind kind;

  @override
  Widget build(BuildContext context) => Container(
    width: 88,
    height: 88,
    decoration: BoxDecoration(
      color: Colors.white,
      shape: BoxShape.circle,
      boxShadow: [
        BoxShadow(color: Colors.white.withValues(alpha: 0.10), spreadRadius: 24),
        BoxShadow(color: Colors.white.withValues(alpha: 0.22), spreadRadius: 11),
      ],
    ),
    child: Icon(kind.icon, size: 42, color: kind.color),
  );
}

class _Instructions extends StatelessWidget {
  const _Instructions({required this.instructions, required this.kind});
  final List<SafetyInstruction> instructions;
  final AlertKind kind;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(26)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.l10n.alertInstructions, style: AppText.h3),
        const SizedBox(height: 12),
        for (final i in instructions)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: kind.softColor, shape: BoxShape.circle),
                  child: Icon(i.icon.icon, size: 21, color: kind.color),
                ),
                const SizedBox(width: 14),
                Expanded(child: Text(i.text, style: AppText.body.copyWith(fontSize: 14.5, fontWeight: FontWeight.w500, height: 1.4))),
              ],
            ),
          ),
      ],
    ),
  );
}

/// "L'eau est-elle dans votre rue ?" : les habitants confirment l'inondation de leur rue.
class _StreetQuestion extends ConsumerStatefulWidget {
  const _StreetQuestion({required this.alertId});
  final String alertId;

  @override
  ConsumerState<_StreetQuestion> createState() => _StreetQuestionState();
}

class _StreetQuestionState extends ConsumerState<_StreetQuestion> {
  bool _sending = false;

  Future<void> _answer(bool yes) async {
    setState(() => _sending = true);
    try {
      await ref.read(streetWaterRepositoryProvider).answer(widget.alertId, waterInStreet: yes);
      HapticFeedback.selectionClick();
      ref.invalidate(streetWaterProvider(widget.alertId));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.errorGenericTitle)));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final status = ref.watch(streetWaterProvider(widget.alertId)).value;
    final mine = status?.myAnswer;
    final count = status?.yesCount;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(26)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.alertStreetQuestion, style: AppText.title.copyWith(color: Colors.white, fontSize: 16)),
          if (mine != null || count != null) ...[
            const SizedBox(height: 3),
            Text(mine != null ? l.alertStreetThanks : l.alertStreetCount(count!), style: AppText.caption.copyWith(color: _mist, fontSize: 13)),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _AnswerButton(label: l.commonYes, selected: mine != false, onTap: _sending ? null : () => _answer(true))),
              const SizedBox(width: 10),
              Expanded(child: _AnswerButton(label: l.commonNo, selected: mine == false, onTap: _sending ? null : () => _answer(false))),
            ],
          ),
        ],
      ),
    );
  }
}

/// Oui / Non : blanc quand la reponse est choisie (ou "Oui" par defaut), voile sinon.
class _AnswerButton extends StatelessWidget {
  const _AnswerButton({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? Colors.white : Colors.white.withValues(alpha: 0.18),
    shape: const StadiumBorder(),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Center(
          heightFactor: 1,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Text(label, style: AppText.title.copyWith(fontSize: 15, fontWeight: FontWeight.w700, color: selected ? AppColors.brand : Colors.white)),
          ),
        ),
      ),
    ),
  );
}

class _LightLink extends StatelessWidget {
  const _LightLink({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(24),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 19, color: Colors.white),
          const SizedBox(width: 8),
          Flexible(child: Text(label, textAlign: TextAlign.center, style: AppText.title.copyWith(color: Colors.white, fontSize: 14))),
        ],
      ),
    ),
  );
}

/// Surface de l'eau qui monte de gauche a droite, avec une vague claire derriere et un liseré blanc.
class _RisingWaterPainter extends CustomPainter {
  const _RisingWaterPainter();

  // Profil de la maquette (largeur 390, hauteur 52) : plat a gauche, monte vers la droite.
  static const _profile = [52.6, 50.8, 50.4, 50.6, 51.0, 48.8, 45.9, 38.3, 29.3, 21.8, 14.2, 8.9, 0.0];

  Path _surface(Size size, double dy) {
    final w = size.width;
    final step = w / (_profile.length - 1);
    final base = size.height - 53;
    final path = Path()..moveTo(0, base + _profile.first + dy);
    for (var i = 1; i < _profile.length; i++) {
      final x0 = step * (i - 1);
      final x1 = step * i;
      final y0 = base + _profile[i - 1] + dy;
      final y1 = base + _profile[i] + dy;
      path.cubicTo(x0 + step / 2, y0, x0 + step / 2, y1, x1, y1);
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final back = _surface(size, -9)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(back, Paint()..color = const Color(0xFF7FB1D0).withValues(alpha: 0.45));

    final front = _surface(size, 0);
    final fill = Path.from(front)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(fill, Paint()..color = AppColors.waterTop);
    canvas.drawPath(
      front,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white.withValues(alpha: 0.7),
    );
  }

  @override
  bool shouldRepaint(_RisingWaterPainter old) => false;
}
