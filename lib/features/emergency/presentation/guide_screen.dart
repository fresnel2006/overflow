import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/headers.dart';
import '../../../core/widgets/water_waves.dart';

/// Consignes de securite lues a voix haute (maquette 12), une par une.
/// Le dioula et le baoule arrivent plus tard : seule la voix francaise du telephone est utilisee.
class GuideScreen extends StatefulWidget {
  const GuideScreen({super.key});

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

enum _Lang { fr, dioula, baoule }

class _GuideScreenState extends State<GuideScreen> {
  final _tts = FlutterTts();
  var _index = 0;
  var _playing = false;
  var _ready = false;

  /// Avancement dans la consigne en cours (0 a 1), donne par la synthese vocale quand elle le permet.
  var _within = 0.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _setup());
  }

  Future<void> _setup() async {
    try {
      await _tts.setLanguage('fr-FR');
      await _tts.setSpeechRate(0.45);
      await _tts.awaitSpeakCompletion(false);
      _tts
        ..setCompletionHandler(_onDone)
        ..setErrorHandler((_) => _stopped())
        ..setCancelHandler(() {})
        ..setProgressHandler((text, start, end, word) {
          if (mounted && text.isNotEmpty) setState(() => _within = end / text.length);
        });
      _ready = true;
      if (mounted) _play(0);
    } catch (_) {
      _stopped();
    }
  }

  List<(IconData, String, String)> _steps(BuildContext context) {
    final l = context.l10n;
    return [
      (LucideIcons.building2, l.guideStep1, l.guideStep1Detail),
      (LucideIcons.waves, l.guideStep2, l.guideStep2Detail),
      (LucideIcons.zapOff, l.guideStep3, l.guideStep3Detail),
      (LucideIcons.triangleAlert, l.guideStep4, l.guideStep4Detail),
      (LucideIcons.users, l.guideStep5, l.guideStep5Detail),
      (LucideIcons.batteryCharging, l.guideStep6, l.guideStep6Detail),
    ];
  }

  Future<void> _play(int index) async {
    final steps = _steps(context);
    final l = context.l10n;
    setState(() {
      _index = index.clamp(0, steps.length - 1);
      _within = 0;
      _playing = true;
    });
    if (!_ready) return;
    final (_, title, detail) = steps[_index];
    await _tts.stop();
    final ok = await _tts.speak('$title. $detail');
    if (ok != 1 && mounted) {
      _stopped();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.voiceUnavailable)));
    }
  }

  void _onDone() {
    if (!mounted || !_playing) return;
    if (_index < _steps(context).length - 1) {
      _play(_index + 1);
    } else {
      setState(() {
        _playing = false;
        _within = 1;
      });
    }
  }

  void _stopped() {
    if (mounted) setState(() => _playing = false);
  }

  Future<void> _toggle() async {
    if (_playing) {
      setState(() => _playing = false);
      await _tts.stop();
    } else {
      final last = _steps(context).length - 1;
      _play(_index == last && _within >= 1 ? 0 : _index);
    }
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final steps = _steps(context);
    final bottom = MediaQuery.paddingOf(context).bottom;
    final progress = ((_index + _within) / steps.length).clamp(0.0, 1.0);
    return Scaffold(
      body: SkyBackground(
        child: Column(
          children: [
            Expanded(
              child: SafeArea(
                bottom: false,
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 22),
                  children: [
                    PageHeader(title: l.guideTitle, fallback: Routes.home),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 2, 20, 16),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final lang in _Lang.values)
                            _LangChip(
                              label: switch (lang) {
                                _Lang.fr => l.guideFrench,
                                _Lang.dioula => l.guideDioula,
                                _Lang.baoule => l.guideBaoule,
                              },
                              selected: lang == _Lang.fr,
                              onTap: lang == _Lang.fr
                                  ? null
                                  : () => ScaffoldMessenger.of(context)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(SnackBar(content: Text(l.guideLangSoon))),
                            ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(22), boxShadow: AppShadows.card),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Column(
                              children: [
                                for (final (i, (icon, title, detail)) in steps.indexed)
                                  _StepRow(icon: icon, title: title, detail: detail, current: i == _index, speaking: i == _index && _playing, onTap: () => _play(i)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            WaterWaves(
              height: 198 + bottom,
              padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + bottom),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Semantics(
                    label: l.guideProgress(_index + 1, steps.length),
                    excludeSemantics: true,
                    child: Row(
                      children: [
                        Text('${_index + 1}', style: AppText.caption.copyWith(color: Colors.white, fontSize: 13)),
                        const SizedBox(width: 13),
                        Expanded(child: _Track(value: progress)),
                        const SizedBox(width: 13),
                        Text('${steps.length}', style: AppText.caption.copyWith(color: Colors.white, fontSize: 13)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _RoundControl(icon: LucideIcons.skipBack, tooltip: l.guidePrevious, onTap: _index == 0 ? null : () => _play(_index - 1)),
                      const SizedBox(width: 24),
                      Tooltip(
                        message: _playing ? l.guidePause : l.guidePlay,
                        child: Material(
                          color: Colors.white,
                          shape: const CircleBorder(side: BorderSide(color: Color(0x24FFFFFF), width: 8, strokeAlign: BorderSide.strokeAlignOutside)),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: _toggle,
                            child: SizedBox(
                              width: 74,
                              height: 74,
                              child: Icon(_playing ? LucideIcons.pause : LucideIcons.play, size: 32, color: AppColors.primary),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 24),
                      _RoundControl(icon: LucideIcons.skipForward, tooltip: l.guideNext, onTap: _index == steps.length - 1 ? null : () => _play(_index + 1)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LangChip extends StatelessWidget {
  const _LangChip({required this.label, required this.selected, this.onTap});
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(42),
        gradient: selected ? const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: AppColors.primaryButton) : null,
        color: selected ? null : AppColors.surface,
        boxShadow: AppShadows.soft,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(42),
          onTap: onTap ?? () {},
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              child: Text(
                label,
                style: AppText.title.copyWith(fontSize: 13.5, fontWeight: selected ? FontWeight.w600 : FontWeight.w500, color: selected ? Colors.white : AppColors.textPrimary),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.icon, required this.title, required this.detail, required this.current, required this.speaking, required this.onTap});
  final IconData icon;
  final String title;
  final String detail;
  final bool current;
  final bool speaking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: current ? AppColors.primarySoft : Colors.transparent,
    child: InkWell(
      onTap: onTap,
      child: AnimatedSize(
        duration: const Duration(milliseconds: 200),
        alignment: Alignment.topCenter,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: current ? 15 : 7),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(color: current ? AppColors.primary : AppColors.primarySoft, shape: BoxShape.circle),
                child: Icon(icon, size: 21, color: current ? Colors.white : AppColors.primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppText.title.copyWith(fontSize: current ? 16 : 15, fontWeight: current ? FontWeight.w700 : FontWeight.w500)),
                    if (current) ...[
                      const SizedBox(height: 3),
                      Text(detail, style: AppText.body.copyWith(fontSize: 14, height: 1.55)),
                    ],
                  ],
                ),
              ),
              if (speaking) ...[const SizedBox(width: 10), const Icon(LucideIcons.volume2, size: 22, color: AppColors.primary)],
            ],
          ),
        ),
      ),
    ),
  );
}

/// Barre d'avancement blanche avec son curseur rond.
class _Track extends StatelessWidget {
  const _Track({required this.value});
  final double value;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 16,
    child: LayoutBuilder(
      builder: (context, box) {
        final x = box.maxWidth * value;
        return Stack(
          alignment: Alignment.centerLeft,
          clipBehavior: Clip.none,
          children: [
            Container(height: 6, decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.26), borderRadius: BorderRadius.circular(3))),
            Container(width: x, height: 6, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(3))),
            Positioned(left: x - 8, child: Container(width: 16, height: 16, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle))),
          ],
        );
      },
    ),
  );
}

class _RoundControl extends StatelessWidget {
  const _RoundControl({required this.icon, required this.tooltip, required this.onTap});
  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Material(
      color: Colors.white.withValues(alpha: 0.14),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(width: 56, height: 56, child: Icon(icon, size: 24, color: Colors.white.withValues(alpha: onTap == null ? 0.4 : 1))),
      ),
    ),
  );
}
