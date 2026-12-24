import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/water_waves.dart';
import 'report_providers.dart';
import 'report_style.dart';
import 'reports_screen.dart' show ReportThumb;

/// Confirmation apres l'envoi d'un signalement (maquette 28).
class ReportSentScreen extends ConsumerWidget {
  const ReportSentScreen({super.key, required this.reportId});
  final String reportId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final report = ref.watch(reportByIdProvider(reportId)).value;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF1560B6), Color(0xFF2A7CD2), Color(0xFF5AAEF0)],
              stops: [0, 0.58, 1],
            ),
          ),
          child: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: box.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(34, 64, 34, 24),
                        child: Column(
                          children: [
                            Container(
                              width: 128,
                              height: 128,
                              margin: const EdgeInsets.all(30),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(color: Colors.white.withValues(alpha: 0.12), spreadRadius: 30),
                                  BoxShadow(color: Colors.white.withValues(alpha: 0.25), spreadRadius: 14),
                                ],
                              ),
                              child: const Icon(LucideIcons.check, size: 64, color: AppColors.success),
                            ),
                            const SizedBox(height: 22),
                            Text(l.reportSentTitle, textAlign: TextAlign.center, style: AppText.h1.copyWith(color: Colors.white, fontSize: 29, height: 1.2)),
                            const SizedBox(height: 10),
                            Text(l.reportSentMessage, textAlign: TextAlign.center, style: AppText.body.copyWith(color: Colors.white, fontSize: 15.5, height: 1.55)),
                          ],
                        ),
                      ),
                    ),
                    WaterWaves(
                      height: 286 + bottom,
                      crest: 40,
                      padding: EdgeInsets.fromLTRB(20, 0, 20, 18 + bottom),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (report != null)
                            Row(
                              children: [
                                ReportThumb(report: report, size: 68),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(report.type.label(l), style: AppText.title.copyWith(color: Colors.white, fontSize: 16)),
                                      Text(l.reportPlace(report.commune), style: AppText.caption.copyWith(color: AppColors.waterCrest, fontSize: 13)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          const SizedBox(height: 22),
                          PrimaryButton(
                            label: l.reportTrack,
                            color: Colors.white,
                            foreground: AppColors.brand,
                            onPressed: () => context.pushReplacement(Routes.report(reportId)),
                          ),
                          const SizedBox(height: 6),
                          TextButton(
                            onPressed: () => context.go(Routes.home),
                            style: TextButton.styleFrom(minimumSize: const Size.fromHeight(52), foregroundColor: Colors.white),
                            child: Text(l.reportBackHome, style: AppText.title.copyWith(color: Colors.white, fontSize: 15)),
                          ),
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
    );
  }
}
