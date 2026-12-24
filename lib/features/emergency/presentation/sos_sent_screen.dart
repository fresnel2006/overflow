import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/water_waves.dart';
import 'emergency_sheet.dart' show callNumber;

/// Donnees affichees apres l'envoi d'un SOS.
class SosSentArgs {
  const SosSentArgs({required this.sentAt, required this.receivedAt, this.place});
  final DateTime sentAt;

  /// Heure de reception par les autorites (accuse du serveur).
  final DateTime receivedAt;

  /// Adresse transmise ("Cocody, Rue des Jardins").
  final String? place;
}

/// SOS envoye (maquette 37) : suivi de la demande et outils pour etre repere plus vite.
class SosSentScreen extends StatefulWidget {
  const SosSentScreen({super.key, required this.args});
  final SosSentArgs args;

  @override
  State<SosSentScreen> createState() => _SosSentScreenState();
}

class _SosSentScreenState extends State<SosSentScreen> {
  FlutterTts? _tts;
  var _siren = false;

  @override
  void dispose() {
    _tts?.stop();
    super.dispose();
  }

  /// "Sirene" vocale : le telephone repete un appel a l'aide, volume au maximum.
  Future<void> _toggleSiren() async {
    final l = context.l10n;
    if (_siren) {
      setState(() => _siren = false);
      await _tts?.stop();
      return;
    }
    final tts = _tts ??= FlutterTts();
    try {
      await tts.setLanguage('fr-FR');
      await tts.setVolume(1);
      await tts.setSpeechRate(0.5);
      tts.setCompletionHandler(() {
        if (_siren && mounted) tts.speak(l.sosSirenText);
      });
      setState(() => _siren = true);
      final ok = await tts.speak(l.sosSirenText);
      if (ok != 1) throw StateError('tts');
    } catch (_) {
      if (!mounted) return;
      setState(() => _siren = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.voiceUnavailable)));
    }
  }

  void _openLight() => Navigator.of(context).push(MaterialPageRoute<void>(fullscreenDialog: true, builder: (_) => const _ScreenLight()));

  void _batteryTips() {
    final l = context.l10n;
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.sosBatteryTitle, style: AppText.h3),
              const SizedBox(height: 12),
              for (final tip in [l.sosBatteryTip1, l.sosBatteryTip2, l.sosBatteryTip3, l.sosBatteryTip4])
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(padding: EdgeInsets.only(top: 2), child: Icon(LucideIcons.circleCheck, size: 18, color: AppColors.success)),
                      const SizedBox(width: 10),
                      Expanded(child: Text(tip, style: AppText.body)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final a = widget.args;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final when = Fmt.time(a.sentAt);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) context.go(Routes.home);
        },
        child: Scaffold(
          body: DecoratedBox(
            decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFD3222B), Color(0xFFA91420)])),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 54, 20, 10),
                      child: Column(
                        children: [
                          Container(
                            width: 92,
                            height: 92,
                            margin: const EdgeInsets.all(26),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(color: Colors.white.withValues(alpha: 0.10), spreadRadius: 26),
                                BoxShadow(color: Colors.white.withValues(alpha: 0.22), spreadRadius: 12),
                              ],
                            ),
                            child: const Icon(LucideIcons.siren, size: 42, color: AppColors.danger),
                          ),
                          const SizedBox(height: 12),
                          Text(l.sosSentTitle, textAlign: TextAlign.center, style: AppText.h1.copyWith(color: Colors.white, fontSize: 31, height: 1.2)),
                          const SizedBox(height: 4),
                          Text(
                            a.place == null ? l.sosSentAt(when) : l.sosSentPlaceAt(a.place!, when),
                            textAlign: TextAlign.center,
                            style: AppText.body.copyWith(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500, height: 1.55),
                          ),
                        ],
                      ),
                    ),
                  ),
                  WaterWaves(
                    height: 546 + bottom,
                    crest: 44,
                    padding: EdgeInsets.fromLTRB(20, 66, 20, 20 + bottom),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(26)),
                          child: Column(
                            children: [
                              _Step(title: l.sosStepSent, subtitle: Fmt.time(a.sentAt), done: true, last: false),
                              _Step(title: l.sosStepReceived, subtitle: Fmt.time(a.receivedAt), done: true, last: false),
                              _Step(title: l.sosStepTeam, subtitle: l.sosStepTeamHint, done: false, last: true),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        PrimaryButton(
                          label: l.sosCall180,
                          icon: LucideIcons.phoneCall,
                          color: Colors.white,
                          foreground: const Color(0xFFC31B25),
                          height: 58,
                          onPressed: () async {
                            final messenger = ScaffoldMessenger.of(context);
                            if (!await callNumber('180')) messenger.showSnackBar(SnackBar(content: Text(l.emergencyCallError('180'))));
                          },
                        ),
                        const SizedBox(height: 22),
                        Text(l.sosBeFound, textAlign: TextAlign.center, style: AppText.caption.copyWith(color: AppColors.waterCrest, fontSize: 13, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 14),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _Tool(icon: LucideIcons.flashlight, label: l.sosLight, onTap: _openLight)),
                            Expanded(child: _Tool(icon: _siren ? LucideIcons.volumeX : LucideIcons.volume2, label: _siren ? l.sosSirenStop : l.sosSiren, active: _siren, onTap: _toggleSiren)),
                            Expanded(child: _Tool(icon: LucideIcons.batteryMedium, label: l.sosBattery, onTap: _batteryTips)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        OutlinePillButton(
                          label: l.sosOutOfDanger,
                          foreground: Colors.white,
                          background: Colors.transparent,
                          borderColor: Colors.white.withValues(alpha: 0.45),
                          onPressed: () => context.go(Routes.home),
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
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.title, required this.subtitle, required this.done, required this.last});
  final String title;
  final String subtitle;
  final bool done;
  final bool last;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Column(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: done ? AppColors.success : const Color(0xFFE1EAF4), shape: BoxShape.circle),
              child: Icon(done ? LucideIcons.check : LucideIcons.users, size: 18, color: done ? Colors.white : AppColors.textSecondary),
            ),
            if (!last)
              Expanded(
                child: Container(width: 3, margin: const EdgeInsets.symmetric(vertical: 4), decoration: BoxDecoration(color: const Color(0xFFD3E2F3), borderRadius: BorderRadius.circular(2))),
              ),
          ],
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: last ? 0 : 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.title.copyWith(fontSize: 15, color: done ? AppColors.textPrimary : AppColors.textSecondary)),
                Text(subtitle, style: AppText.bodyMuted.copyWith(fontSize: 13)),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _Tool extends StatelessWidget {
  const _Tool({required this.icon, required this.label, required this.onTap, this.active = false});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    toggled: active,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: active ? 0.35 : 0.15), shape: BoxShape.circle),
              child: Icon(icon, size: 26, color: Colors.white),
            ),
            const SizedBox(height: 8),
            Text(label, textAlign: TextAlign.center, style: AppText.caption.copyWith(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    ),
  );
}

/// Ecran blanc qui clignote : se voit de loin dans le noir.
class _ScreenLight extends StatefulWidget {
  const _ScreenLight();

  @override
  State<_ScreenLight> createState() => _ScreenLightState();
}

class _ScreenLightState extends State<_ScreenLight> {
  late final Timer _timer = Timer.periodic(const Duration(milliseconds: 600), (_) => setState(() => _on = !_on));
  var _on = true;

  @override
  void initState() {
    super.initState();
    _timer;
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    // Animations reduites : lumiere fixe, sans clignotement.
    final steady = MediaQuery.disableAnimationsOf(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: ColoredBox(
          color: steady || _on ? Colors.white : const Color(0xFFFFE4E4),
          child: SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(padding: const EdgeInsets.all(24), child: Text(l.sosLightClose, textAlign: TextAlign.center, style: AppText.bodyMuted)),
            ),
          ),
        ),
      ),
    );
  }
}
