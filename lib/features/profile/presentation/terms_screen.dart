import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/headers.dart';

/// Conditions d'utilisation et politique de confidentialite.
class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: SkyBackground(
        child: SafeArea(
          child: Column(
            children: [
              PageHeader(title: l.termsTitle, fallback: '/welcome'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                  children: [
                    AppCard(
                      radius: 24,
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.termsBody, style: AppText.body.copyWith(fontSize: 15.5, height: 1.6)),
                          const SizedBox(height: 22),
                          Text(l.termsCredits, style: AppText.title.copyWith(fontSize: 16)),
                          const SizedBox(height: 6),
                          Text(l.termsCreditsBody, style: AppText.bodyMuted.copyWith(fontSize: 13.5, height: 1.55)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
