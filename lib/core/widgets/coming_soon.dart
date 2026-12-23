import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/l10n.dart';
import '../theme/app_colors.dart';
import 'headers.dart';
import 'state_views.dart';

/// Page "Bientot disponible" d'une fonction en preparation.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key, required this.title, this.message, this.icon = LucideIcons.hourglass});

  final String title;
  final String? message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: SkyBackground(
        child: SafeArea(
          child: Column(
            children: [
              PageHeader(title: title),
              Expanded(child: MessageView(icon: icon, iconColor: AppColors.primary, title: l.commonComingSoon, message: message)),
            ],
          ),
        ),
      ),
    );
  }
}
