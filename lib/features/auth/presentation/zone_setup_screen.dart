import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/headers.dart';
import '../../../core/widgets/water_waves.dart';
import '../../profile/presentation/widgets/commune_picker.dart';
import 'auth_providers.dart';

/// Premiere connexion : choix de la commune suivie avant d'entrer dans l'application.
class ZoneSetupScreen extends ConsumerStatefulWidget {
  const ZoneSetupScreen({super.key});

  @override
  ConsumerState<ZoneSetupScreen> createState() => _ZoneSetupScreenState();
}

class _ZoneSetupScreenState extends ConsumerState<ZoneSetupScreen> {
  String? _selected;
  var _saving = false;

  Future<void> _confirm() async {
    final l = context.l10n;
    setState(() => _saving = true);
    try {
      await ref.read(authRepositoryProvider).updateProfile(commune: _selected);
      // Le routeur envoie vers l'accueil des que le profil contient une commune.
    } on AppException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(describeError(l, e).message)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final pad = MediaQuery.paddingOf(context);
    return Scaffold(
      body: Stack(
        children: [
          const PageSky(height: 330),
          Positioned.fill(
            child: CommunePicker(
              selected: _selected,
              onSelected: (c) => setState(() => _selected = c.name),
              bottomPadding: 150 + pad.bottom,
              header: Padding(
                padding: EdgeInsets.fromLTRB(0, pad.top, 0, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(padding: EdgeInsets.fromLTRB(16, 16, 16, 0), child: BrandWordmark(logoSize: 32, fontSize: 19)),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.authZoneTitle, style: AppText.h1.copyWith(fontSize: 28)),
                          const SizedBox(height: 6),
                          Text(l.authZoneSubtitle, style: AppText.bodyMuted),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Bouton blanc pose dans les vagues, toujours visible.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: WaterWaves(
              height: 134 + pad.bottom,
              crest: 28,
              padding: EdgeInsets.fromLTRB(20, 0, 20, 18 + pad.bottom),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: PrimaryButton(label: l.authZoneConfirm, color: Colors.white, foreground: AppColors.heroEnd, loading: _saving, onPressed: _selected == null ? null : _confirm),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
