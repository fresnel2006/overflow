import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/headers.dart';
import '../../../core/widgets/water_waves.dart';
import '../../auth/presentation/auth_providers.dart';

/// Ecran d'accueil (maquette 1) : ciel bleu, logo dans un cercle blanc, photo du Plateau
/// fondue dans le ciel et bouton blanc "Commencer" pose dans les vagues.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final restoring = ref.watch(authStateProvider).isLoading;
    final pad = MediaQuery.paddingOf(context);
    final compact = MediaQuery.sizeOf(context).height < 700;
    final logo = compact ? 104.0 : 134.0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.sky.first,
        body: LayoutBuilder(
          builder: (context, box) => Stack(
            fit: StackFit.expand,
            children: [
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF155FB6), Color(0xFF2E83D8), Color(0xFF8CC4F2)], stops: [0, 0.45, 0.7]),
                  ),
                ),
              ),
              // Le Plateau vu de la lagune, fondu dans le ciel par le haut.
              Positioned(
                left: 0,
                right: 0,
                bottom: 94 + pad.bottom,
                height: box.maxHeight * 0.5,
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (r) => const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black], stops: [0, 0.34]).createShader(r),
                  child: Image.asset(
                    'assets/images/design/plateau_large.jpg',
                    fit: BoxFit.cover,
                    alignment: const Alignment(0.16, 0),
                    cacheWidth: box.maxWidth > 0 ? (box.maxWidth * MediaQuery.devicePixelRatioOf(context)).round() : null,
                    semanticLabel: l.welcomePhotoLabel,
                  ),
                ),
              ),
              SafeArea(
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    children: [
                      SizedBox(height: compact ? 14 : 30),
                      Container(
                        width: logo,
                        height: logo,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(color: Colors.white.withValues(alpha: 0.18), spreadRadius: 12),
                            const BoxShadow(color: Color(0x800A3C82), blurRadius: 44, offset: Offset(0, 24), spreadRadius: -12),
                          ],
                        ),
                        child: Center(child: OverflowLogo(size: logo * 0.88)),
                      ),
                      SizedBox(height: compact ? 16 : 24),
                      Text(l.appName, style: AppText.display.copyWith(color: Colors.white, fontSize: compact ? 36 : 43, fontWeight: FontWeight.w800, letterSpacing: -0.6)),
                      const SizedBox(height: 4),
                      Text(l.appTagline, style: AppText.body.copyWith(color: Colors.white, fontSize: 15.5, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 18),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 34),
                        child: Text(
                          l.splashHeadline,
                          textAlign: TextAlign.center,
                          style: AppText.h3.copyWith(color: Colors.white, fontSize: compact ? 18 : 20, height: 1.3),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: WaterWaves(
                  height: 178 + pad.bottom,
                  crest: 64,
                  padding: EdgeInsets.fromLTRB(24, 0, 24, 34 + pad.bottom),
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: PrimaryButton(label: l.splashStart, color: Colors.white, foreground: AppColors.heroEnd, height: 58, loading: restoring, onPressed: () => context.push(Routes.login)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
