import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/coming_soon.dart';

/// Jumeau numerique 3D : en attente de la nouvelle version.
///
/// Les boutons "Vue 3D", "Jumeau numerique 3D" et "Voir en 3D" ouvrent cet ecran avec le site
/// ([siteId]) et la station ([stationId]) concernes : la nouvelle vue n'aura qu'a les reprendre.
class DigitalTwinScreen extends StatelessWidget {
  const DigitalTwinScreen({super.key, this.siteId, this.stationId});

  final String? siteId;
  final String? stationId;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ComingSoonScreen(title: l.twinTitle, message: l.twinComingSoonMessage, icon: LucideIcons.box);
  }
}
