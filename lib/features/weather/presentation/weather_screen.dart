import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/headers.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/water_waves.dart';
import '../domain/weather.dart';
import 'weather_providers.dart';
import 'weather_style.dart';

/// Meteo de la commune suivie (maquette 25).
class WeatherScreen extends ConsumerWidget {
  const WeatherScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return SkyBackground(
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            PageHeader(title: l.weatherTitle),
            Expanded(
              child: AsyncValueView(
                value: ref.watch(weatherProvider),
                onRetry: () => ref.invalidate(weatherProvider),
                data: (w) => RefreshIndicator(
                  onRefresh: () => ref.refresh(weatherProvider.future),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                    children: [
                      _TodayCard(forecast: w),
                      if (w.today.condition.isRainy || w.daily.take(2).any((d) => d.rainProbabilityPct >= 70)) ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(color: const Color(0xFFFEF1CF), borderRadius: BorderRadius.circular(20)),
                          child: Row(
                            children: [
                              const Icon(LucideIcons.umbrella, size: 22, color: AppColors.warningText),
                              const SizedBox(width: 13),
                              Expanded(
                                child: Text(l.weatherRainAdvice, style: AppText.body.copyWith(color: const Color(0xFF6B4600), fontWeight: FontWeight.w500, fontSize: 13.5, height: 1.45)),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (w.hourly.isNotEmpty) ...[const SizedBox(height: 14), _HourlyCard(hours: w.hourly)],
                      SectionTitle(l.weatherForecast5),
                      AppCard(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Column(
                          children: [
                            for (final (i, d) in w.daily.indexed) ...[
                              if (i > 0) const CardDivider(),
                              _DayRow(day: d),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(l.weatherFooter(w.commune, Fmt.time(w.updatedAt)), textAlign: TextAlign.center, style: AppText.bodyMuted.copyWith(fontSize: 13)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Carte du jour : ciel bleu, illustration, eau en bas avec l'indice de confiance.
class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.forecast});
  final WeatherForecast forecast;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = forecast.today;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF155FB6), Color(0xFF3B92E2)]),
        boxShadow: const [BoxShadow(color: Color(0x8C12488C), offset: Offset(0, 18), blurRadius: 36, spreadRadius: -16)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 12, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.weatherTodayIn(forecast.commune), style: AppText.label.copyWith(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text('${t.minC.round()}° / ${t.maxC.round()}°', style: AppText.display.copyWith(fontSize: 40, color: Colors.white, height: 1.12)),
                      ),
                      Text(t.condition.label(l), style: AppText.title.copyWith(color: Colors.white, fontSize: 16)),
                    ],
                  ),
                ),
                SizedBox(width: 132, height: 120, child: WeatherIllustration(condition: t.condition)),
              ],
            ),
          ),
          WaterWaves(
            height: 70,
            crest: 18,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Row(
                children: [
                  Expanded(child: Text(l.weatherConfidenceLabel, style: AppText.label.copyWith(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500))),
                  Text('${forecast.confidencePct} %', style: AppText.title.copyWith(color: Colors.white, fontSize: 15)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HourlyCard extends StatelessWidget {
  const _HourlyCard({required this.hours});
  final List<HourlyForecast> hours;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
    child: Row(
      children: [
        for (final h in hours)
          Expanded(
            child: Column(
              children: [
                Text(Fmt.hour(h.time), style: AppText.body.copyWith(fontSize: 13)),
                const SizedBox(height: 9),
                Icon(h.condition.icon, size: 26, color: h.condition == WeatherCondition.clear ? AppColors.warning : AppColors.primary),
                const SizedBox(height: 9),
                Text('${h.tempC.round()}°', style: AppText.title.copyWith(fontSize: 16, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
      ],
    ),
  );
}

class _DayRow extends StatelessWidget {
  const _DayRow({required this.day});
  final DailyForecast day;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    child: Row(
      children: [
        Expanded(child: Text(Fmt.weekday(day.date), style: AppText.title.copyWith(fontSize: 15, fontWeight: FontWeight.w500))),
        const SizedBox(width: 8),
        SizedBox(
          width: 62,
          child: Row(
            children: [
              const Icon(LucideIcons.droplet, size: 15, color: AppColors.primary),
              const SizedBox(width: 4),
              Flexible(child: Text('${day.rainProbabilityPct} %', maxLines: 1, style: AppText.label.copyWith(fontSize: 13, color: AppColors.primary, fontWeight: FontWeight.w600))),
            ],
          ),
        ),
        const SizedBox(width: 14),
        Icon(day.condition.icon, size: 24, color: day.condition == WeatherCondition.clear ? AppColors.warning : AppColors.primary),
        const SizedBox(width: 14),
        SizedBox(width: 34, child: Text('${day.maxC.round()}°', textAlign: TextAlign.right, style: AppText.title.copyWith(fontSize: 15, fontWeight: FontWeight.w700))),
        const SizedBox(width: 2),
        SizedBox(width: 34, child: Text('${day.minC.round()}°', textAlign: TextAlign.right, style: AppText.body.copyWith(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.textSecondary))),
      ],
    ),
  );
}

/// Illustration du temps : soleil, nuage blanc, gouttes ou eclair selon la condition.
class WeatherIllustration extends StatelessWidget {
  const WeatherIllustration({super.key, required this.condition});
  final WeatherCondition condition;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(child: CustomPaint(painter: _IllustrationPainter(condition)));
}

class _IllustrationPainter extends CustomPainter {
  const _IllustrationPainter(this.condition);
  final WeatherCondition condition;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final sun = condition == WeatherCondition.clear || condition == WeatherCondition.partlyCloudy || condition == WeatherCondition.rain || condition == WeatherCondition.drizzle;
    final cloud = condition != WeatherCondition.clear;
    if (sun) {
      final c = cloud ? Offset(w * 0.72, size.height * 0.22) : Offset(w * 0.5, size.height * 0.42);
      final r = cloud ? w * 0.16 : w * 0.26;
      canvas.drawCircle(c, r, Paint()..color = const Color(0xFFF9C74F));
    }
    if (cloud) {
      final top = size.height * 0.12;
      final paint = Paint()..color = Colors.white;
      final shade = Paint()..color = const Color(0xFFDCEBFC);
      final body = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.04, top + w * 0.2, w * 0.9, w * 0.26), Radius.circular(w * 0.13));
      canvas.drawRRect(body.shift(const Offset(0, 4)), shade);
      canvas.drawCircle(Offset(w * 0.36, top + w * 0.22), w * 0.2, paint);
      canvas.drawCircle(Offset(w * 0.6, top + w * 0.2), w * 0.16, paint);
      canvas.drawRRect(body, paint);
    }
    final rainy = condition.isRainy && condition != WeatherCondition.storm;
    if (rainy) {
      final drop = Paint()
        ..color = Colors.white.withValues(alpha: 0.85)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;
      final y0 = size.height * 0.66;
      final heavy = condition == WeatherCondition.heavyRain;
      final count = condition == WeatherCondition.drizzle ? 3 : (heavy ? 6 : 5);
      for (var i = 0; i < count; i++) {
        final x = w * (0.2 + i * 0.6 / (count - 1));
        final dy = (i.isEven ? 0.0 : 0.12) * size.height;
        canvas.drawLine(Offset(x, y0 + dy), Offset(x - 5, y0 + dy + size.height * 0.14), drop);
      }
    }
    if (condition == WeatherCondition.storm) {
      final bolt = Path()
        ..moveTo(w * 0.52, size.height * 0.6)
        ..lineTo(w * 0.4, size.height * 0.8)
        ..lineTo(w * 0.5, size.height * 0.8)
        ..lineTo(w * 0.44, size.height * 0.98)
        ..lineTo(w * 0.62, size.height * 0.74)
        ..lineTo(w * 0.52, size.height * 0.74)
        ..lineTo(w * 0.58, size.height * 0.6)
        ..close();
      canvas.drawPath(bolt, Paint()..color = const Color(0xFFF9C74F));
    }
  }

  @override
  bool shouldRepaint(_IllustrationPainter old) => old.condition != condition;
}
