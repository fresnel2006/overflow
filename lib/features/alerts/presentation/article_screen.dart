import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/headers.dart';
import '../../../core/widgets/state_views.dart';
import '../domain/awareness_article.dart';
import 'alert_providers.dart';
import 'alerts_screen.dart' show ArticlePhoto;

/// Fiche de sensibilisation complete.
class ArticleScreen extends ConsumerWidget {
  const ArticleScreen({super.key, required this.articleId});
  final String articleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final articles = ref.watch(articlesProvider);
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: AsyncValueView(
        value: articles,
        onRetry: () => ref.invalidate(articlesProvider),
        data: (list) {
          final a = list.where((a) => a.id == articleId).firstOrNull;
          if (a == null) {
            return SafeArea(
              child: Column(
                children: [
                  PageHeader(title: l.alertsAwarenessTitle, fallback: Routes.alertsFilter('tips')),
                  const Expanded(child: ErrorView(error: NotFoundException())),
                ],
              ),
            );
          }
          // Un article sur les caniveaux ou les dechets propose de signaler un caniveau bouche.
          final canReport = a.icon == ArticleIcon.waste || a.icon == ArticleIcon.drain;
          final top = MediaQuery.paddingOf(context).top;
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light,
            child: Stack(
              children: [
                SingleChildScrollView(
                  child: Stack(
                    children: [
                      SizedBox(
                        height: 316,
                        width: double.infinity,
                        child: ArticlePhoto(icon: a.icon, alignment: const Alignment(0, -0.3)),
                      ),
                      // La feuille blanche recouvre le bas de la photo.
                      Padding(
                        padding: const EdgeInsets.only(top: 286),
                        child: Container(
                          decoration: const BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                          ),
                          padding: EdgeInsets.fromLTRB(20, 26, 20, 0 + MediaQuery.paddingOf(context).bottom),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(a.title, style: AppText.h1.copyWith(fontSize: 26, height: 1.2)),
                              const SizedBox(height: 6),
                              Text(Fmt.date(a.publishedAt), style: AppText.caption.copyWith(fontSize: 13)),
                              const SizedBox(height: 16),
                              Text(a.summary, style: AppText.body.copyWith(fontSize: 15.5, fontWeight: FontWeight.w600, height: 1.55)),
                              for (final p in a.paragraphs) ...[const SizedBox(height: 12), Text(p, style: AppText.body.copyWith(fontSize: 15.5, height: 1.65))],
                              if (a.tips.isNotEmpty) ...[
                                const SizedBox(height: 22),
                                Container(
                                  padding: const EdgeInsets.fromLTRB(18, 20, 18, 8),
                                  decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(24)),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(l.awarenessKeyPoints, style: AppText.h3),
                                      const SizedBox(height: 12),
                                      for (final t in a.tips)
                                        Padding(
                                          padding: const EdgeInsets.only(bottom: 12),
                                          child: Row(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                width: 26,
                                                height: 26,
                                                decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle),
                                                child: const Icon(LucideIcons.check, size: 16, color: Colors.white),
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(child: Text(t, style: AppText.body.copyWith(fontSize: 14.5, height: 1.55))),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                              const SizedBox(height: 20),
                              if (canReport) ...[PrimaryButton(label: l.awarenessReportDrain, icon: LucideIcons.camera, onPressed: () => context.push(Routes.newReport)), const SizedBox(height: 10)],
                              OutlinePillButton(
                                label: l.awarenessAskAi,
                                leading: const Icon(LucideIcons.sparkles, size: 19, color: AppColors.primary),
                                onPressed: () => context.push(Routes.assistant(question: a.title)),
                              ),
                              const SizedBox(height: 28),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 20,
                  top: top + 22,
                  child: CircleIconButton(
                    icon: LucideIcons.arrowLeft,
                    size: 46,
                    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                    onPressed: () => context.canPop() ? context.pop() : context.go(Routes.alertsFilter('tips')),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
