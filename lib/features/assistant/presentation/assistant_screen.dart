import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/headers.dart';
import '../../../core/widgets/water_waves.dart';
import '../../alerts/domain/flood_alert.dart';
import '../../alerts/presentation/alert_providers.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../water_levels/presentation/station_providers.dart';
import '../domain/assistant.dart';
import 'assistant_providers.dart';

/// Assistant Overflow (Gemini) : conseils de securite et explication d'une alerte.
class AssistantScreen extends ConsumerStatefulWidget {
  const AssistantScreen({super.key, this.alertId, this.initialQuestion});

  /// Alerte a expliquer (depuis l'ecran d'alerte).
  final String? alertId;
  final String? initialQuestion;

  @override
  ConsumerState<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends ConsumerState<AssistantScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _messages = <ChatMessage>[];
  var _thinking = false;

  @override
  void initState() {
    super.initState();
    _input.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final l = context.l10n;
      if (widget.alertId != null) {
        _send(l.assistantSuggestExplain);
      } else if (widget.initialQuestion != null) {
        _send(widget.initialQuestion!);
      }
    });
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Resume de la situation transmis a l'IA (zone, mesures, alertes en cours).
  Future<AssistantContext> _context() async {
    final commune = ref.read(userCommuneProvider);
    final stations = ref.read(myZoneStationsProvider).value ?? const [];
    final active = ref.read(activeAlertsProvider);
    final situation = [
      for (final s in stations) '${s.name} (${s.place}) : ${Fmt.cm(s.levelCm)}, niveau ${s.severity.name}, tendance ${s.trend.name}',
      for (final a in active) 'Alerte en cours : ${a.location}, ${a.severity.name}',
    ].join('; ');

    String? explain;
    if (widget.alertId != null) {
      try {
        final FloodAlert a = await ref.read(alertByIdProvider(widget.alertId!).future);
        explain = '${a.kind.name} (${a.severity.name}) a ${a.location}, le ${Fmt.dateTime(a.createdAt)}'
            '${a.levelCm == null ? '' : ', niveau mesure ${Fmt.cm(a.levelCm!)} (${a.trend.name})'}. ${a.message ?? ''}';
      } catch (_) {
        explain = null;
      }
    }
    return AssistantContext(commune: commune, situation: situation.isEmpty ? null : situation, alertToExplain: explain);
  }

  Future<void> _send(String text, {bool retry = false}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _thinking) return;
    setState(() {
      if (retry) {
        final i = _messages.lastIndexWhere((m) => m.role == ChatRole.user);
        if (i >= 0) _messages[i] = _messages[i].copyWith(failed: false);
      } else {
        _messages.add(ChatMessage(role: ChatRole.user, text: trimmed, time: DateTime.now()));
      }
      _thinking = true;
      _input.clear();
    });
    _scrollToEnd();
    try {
      final reply = await ref.read(assistantRepositoryProvider).reply(List.of(_messages), await _context());
      if (!mounted) return;
      setState(() => _messages.add(ChatMessage(role: ChatRole.assistant, text: reply, time: DateTime.now())));
    } catch (_) {
      if (!mounted) return;
      setState(() {
        final i = _messages.lastIndexWhere((m) => m.role == ChatRole.user);
        if (i >= 0) _messages[i] = _messages[i].copyWith(failed: true);
      });
    } finally {
      if (mounted) setState(() => _thinking = false);
      _scrollToEnd();
    }
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final connected = ref.watch(assistantRepositoryProvider).isConnectedToAi;
    final asked = {for (final m in _messages) if (m.role == ChatRole.user) m.text};
    final suggestions = [
      if (widget.alertId != null) l.assistantSuggestExplain,
      l.assistantSuggest1,
      l.assistantSuggest2,
      l.assistantSuggest3,
    ].where((s) => !asked.contains(s)).take(_messages.isEmpty ? 4 : 2).toList();
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      body: SkyBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              PageHeader(
                title: l.assistantTitle,
                subtitle: Text(connected ? l.assistantSubtitleAi : l.assistantSubtitleOffline, style: AppText.bodyMuted.copyWith(fontSize: 13)),
                trailing: Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Tooltip(
                    message: connected ? l.assistantSubtitleAi : l.assistantSubtitleOffline,
                    child: Icon(connected ? LucideIcons.sparkles : LucideIcons.wifiOff, size: 20, color: connected ? AppColors.primary : AppColors.textSecondary),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 18),
                  children: [
                    _Bubble(message: ChatMessage(role: ChatRole.assistant, text: l.assistantWelcome, time: DateTime.now())),
                    for (final m in _messages)
                      _Bubble(message: m, onRetry: m.failed ? () => _send(m.text, retry: true) : null, errorText: l.assistantError),
                    if (_thinking) const _Typing(),
                  ],
                ),
              ),
              if (!_thinking && suggestions.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [for (final s in suggestions) _Suggestion(label: s, onTap: () => _send(s))],
                    ),
                  ),
                ),
              // Saisie posee dans l'eau, avec le rappel que l'assistant ne remplace pas les autorites.
              WaterWaves(
                height: 150 + bottom,
                crest: 40,
                padding: EdgeInsets.fromLTRB(16, 0, 16, 14 + bottom),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _input,
                            minLines: 1,
                            maxLines: 3,
                            textCapitalization: TextCapitalization.sentences,
                            textInputAction: TextInputAction.send,
                            onSubmitted: _send,
                            style: AppText.body.copyWith(fontSize: 14.5),
                            decoration: InputDecoration(
                              hintText: l.assistantInputHint,
                              hintStyle: AppText.body.copyWith(fontSize: 14.5, color: AppColors.textSecondary),
                              fillColor: AppColors.surface,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(26), borderSide: BorderSide.none),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(26), borderSide: BorderSide.none),
                              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(26), borderSide: const BorderSide(color: AppColors.primary)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 9),
                        _SendButton(
                          tooltip: l.assistantSend,
                          onPressed: _input.text.trim().isEmpty || _thinking ? null : () => _send(_input.text),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(l.assistantDisclaimer, textAlign: TextAlign.center, style: AppText.caption.copyWith(fontSize: 11.5, color: AppColors.waterCrest)),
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

class _Suggestion extends StatelessWidget {
  const _Suggestion({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    shape: const StadiumBorder(side: BorderSide(color: AppColors.border)),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 42),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Text(label, style: AppText.label.copyWith(fontSize: 13, color: AppColors.primary, fontWeight: FontWeight.w500)),
        ),
      ),
    ),
  );
}

/// Bouton rond d'envoi, bleu en degrade ; voile quand il n'y a rien a envoyer.
class _SendButton extends StatelessWidget {
  const _SendButton({required this.tooltip, required this.onPressed});
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: onPressed == null
            ? null
            : const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF2F8DE4), Color(0xFF1868C4)]),
        color: onPressed == null ? Colors.white.withValues(alpha: 0.22) : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: const SizedBox(width: 52, height: 52, child: Icon(LucideIcons.send, size: 21, color: Colors.white)),
        ),
      ),
    ),
  );
}

/// Logo de l'assistant dans un cercle blanc.
class _Avatar extends StatelessWidget {
  const _Avatar();

  @override
  Widget build(BuildContext context) => Container(
    width: 38,
    height: 38,
    alignment: Alignment.center,
    decoration: const BoxDecoration(color: AppColors.surface, shape: BoxShape.circle, boxShadow: AppShadows.soft),
    child: const OverflowLogo(size: 26),
  );
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, this.onRetry, this.errorText});
  final ChatMessage message;
  final VoidCallback? onRetry;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final mine = message.role == ChatRole.user;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: mine ? MainAxisAlignment.end : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (!mine) ...[const _Avatar(), const SizedBox(width: 9)],
              Flexible(
                child: Container(
                  constraints: BoxConstraints(maxWidth: mine ? 290 : 300),
                  padding: mine ? const EdgeInsets.symmetric(horizontal: 17, vertical: 13) : const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: mine ? null : AppColors.surface,
                    gradient: mine ? const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: AppColors.primaryButton) : null,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(22),
                      topRight: const Radius.circular(22),
                      bottomLeft: Radius.circular(mine ? 22 : 6),
                      bottomRight: Radius.circular(mine ? 6 : 22),
                    ),
                    boxShadow: mine ? null : AppShadows.card,
                  ),
                  child: mine
                      ? SelectableText(message.text, style: AppText.body.copyWith(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w500, height: 1.45))
                      : _RichReply(text: message.text),
                ),
              ),
            ],
          ),
          if (onRetry != null)
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(LucideIcons.refreshCw, size: 14, color: AppColors.danger),
              label: Text(errorText ?? '', style: AppText.caption.copyWith(color: AppColors.danger)),
            ),
        ],
      ),
    );
  }
}

/// Reponse de l'assistant : les lignes en liste ("- ", "* ", "• ") deviennent des coches vertes.
class _RichReply extends StatelessWidget {
  const _RichReply({required this.text});
  final String text;

  static final _bullet = RegExp(r'^\s*(?:[-*\u2022]|\d+[.)])\s+');

  @override
  Widget build(BuildContext context) {
    final style = AppText.body.copyWith(fontSize: 14.5, height: 1.55);
    final lines = text.split('\n').where((e) => e.trim().isNotEmpty).toList();
    if (!lines.any(_bullet.hasMatch)) return SelectableText(text, style: style);
    return SelectionArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, line) in lines.indexed)
            if (_bullet.hasMatch(line))
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(padding: EdgeInsets.only(top: 3), child: Icon(LucideIcons.check, size: 17, color: AppColors.success)),
                    const SizedBox(width: 9),
                    Expanded(child: Text(line.replaceFirst(_bullet, '').replaceAll('**', ''), style: style)),
                  ],
                ),
              )
            else
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
                child: Text(line.replaceAll('**', ''), style: style),
              ),
        ],
      ),
    );
  }
}

class _Typing extends StatefulWidget {
  const _Typing();

  @override
  State<_Typing> createState() => _TypingState();
}

class _TypingState extends State<_Typing> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const _Avatar(),
      const SizedBox(width: 9),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18), boxShadow: AppShadows.soft),
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, _) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 3; i++)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.3 + 0.7 * (((_c.value * 3 - i) % 3) < 1 ? 1 : 0)),
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    ],
  );
}
