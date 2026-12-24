import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/domain/commune.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../../../core/services/location_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/headers.dart';
import '../../../core/widgets/water_waves.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../profile/presentation/widgets/commune_picker.dart';
import '../domain/citizen_report.dart';
import 'report_providers.dart';
import 'report_style.dart';

/// Formulaire "Signaler un probleme" (maquette 9).
class NewReportScreen extends ConsumerStatefulWidget {
  const NewReportScreen({super.key});

  @override
  ConsumerState<NewReportScreen> createState() => _NewReportScreenState();
}

enum _LocState { locating, auto, manual, unavailable }

class _NewReportScreenState extends ConsumerState<NewReportScreen> {
  static const _maxChars = 200;

  final _description = TextEditingController();
  final _picker = ImagePicker();
  var _type = ReportType.blockedDrain;
  XFile? _photo;
  var _loc = _LocState.locating;
  GeoPoint? _point;
  String? _commune;
  var _sending = false;
  String? _descriptionError;

  @override
  void initState() {
    super.initState();
    _description.addListener(() => setState(() {}));
    _commune = ref.read(userCommuneProvider);
    _locate();
  }

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  Future<void> _locate() async {
    setState(() => _loc = _LocState.locating);
    try {
      final p = await ref.read(locationServiceProvider).current();
      if (!mounted) return;
      setState(() {
        _point = p;
        _commune = nearestCommune(p.lat, p.lon).name;
        _loc = _LocState.auto;
      });
    } on LocationException {
      if (mounted) setState(() => _loc = _LocState.unavailable);
    }
  }

  Future<void> _pickPhoto() async {
    final l = context.l10n;
    final source = await showModalBottomSheet<ImageSource?>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(leading: const Icon(LucideIcons.camera), title: Text(l.reportTakePhoto), onTap: () => Navigator.pop(ctx, ImageSource.camera)),
            ListTile(leading: const Icon(LucideIcons.image), title: Text(l.reportFromGallery), onTap: () => Navigator.pop(ctx, ImageSource.gallery)),
            if (_photo != null)
              ListTile(
                leading: const Icon(LucideIcons.trash2, color: AppColors.danger),
                title: Text(l.reportRemovePhoto, style: const TextStyle(color: AppColors.danger)),
                onTap: () {
                  setState(() => _photo = null);
                  Navigator.pop(ctx);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (source == null) return;
    try {
      // Photo compressee pour les connexions lentes.
      final file = await _picker.pickImage(source: source, maxWidth: 1600, imageQuality: 75);
      if (file != null && mounted) setState(() => _photo = file);
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.reportErrorPhoto)));
    }
  }

  Future<void> _chooseCommune() async {
    final l = context.l10n;
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => SizedBox(
        height: MediaQuery.sizeOf(ctx).height * 0.75,
        child: Column(
          children: [
            Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 12), child: Text(l.reportPickCommune, style: AppText.h3)),
            Expanded(child: CommunePicker(selected: _commune, onSelected: (c) => Navigator.pop(ctx, c.name))),
          ],
        ),
      ),
    );
    if (picked != null) {
      setState(() {
        _commune = picked;
        _loc = _LocState.manual;
        final c = communeByName(picked);
        _point = c == null ? null : GeoPoint(c.lat, c.lon);
      });
    }
  }

  Future<void> _submit() async {
    final l = context.l10n;
    final text = _description.text.trim();
    setState(() => _descriptionError = text.length < 5 ? l.reportErrorDescription : null);
    if (_descriptionError != null || _commune == null) return;
    FocusScope.of(context).unfocus();
    setState(() => _sending = true);
    try {
      final report = await ref.read(reportRepositoryProvider).submit(
        NewReport(type: _type, description: text, commune: _commune!, lat: _point?.lat, lon: _point?.lon, photoPath: _photo?.path),
      );
      ref.invalidate(myReportsProvider);
      if (!mounted) return;
      context.pushReplacement(Routes.reportSent(report.id));
    } on AppException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(describeError(l, e).message)));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final fieldBorder = OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: const BorderSide(color: AppColors.border));
    return Scaffold(
      body: SkyBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              PageHeader(title: l.reportFormTitle, fallback: Routes.reports),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  children: [
                    _PhotoZone(photo: _photo, prompt: l.reportPhotoPrompt, changeLabel: l.reportChangePhoto, onTap: _pickPhoto),
                    const SizedBox(height: 20),
                    Text(l.reportType, style: AppText.title.copyWith(fontSize: 16)),
                    const SizedBox(height: 12),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final (i, t) in ReportType.values.indexed) ...[
                            if (i > 0) const SizedBox(width: 10),
                            Expanded(child: _TypeTile(type: t, selected: t == _type, onTap: () => setState(() => _type = t))),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(l.reportDescription, style: AppText.title.copyWith(fontSize: 16)),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _description,
                      maxLines: 4,
                      minLines: 3,
                      maxLength: _maxChars,
                      textCapitalization: TextCapitalization.sentences,
                      style: AppText.body.copyWith(fontSize: 15, height: 1.55),
                      decoration: InputDecoration(
                        hintText: l.reportDescriptionHint,
                        errorText: _descriptionError,
                        fillColor: AppColors.surface,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                        border: fieldBorder,
                        enabledBorder: fieldBorder,
                        focusedBorder: fieldBorder.copyWith(borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
                      ),
                      buildCounter: (_, {required currentLength, required isFocused, maxLength}) =>
                          Text('$currentLength/$maxLength', style: AppText.caption.copyWith(fontSize: 13)),
                    ),
                    const SizedBox(height: 12),
                    Text(l.reportLocation, style: AppText.title.copyWith(fontSize: 16)),
                    const SizedBox(height: 12),
                    _LocationBox(commune: _commune, state: _loc, onModify: _chooseCommune, onRetry: _locate),
                  ],
                ),
              ),
              // Envoi pose dans l'eau.
              WaterWaves(
                height: 112 + bottom,
                crest: 22,
                padding: EdgeInsets.fromLTRB(20, 0, 20, 14 + bottom),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: PrimaryButton(
                    label: l.reportSend,
                    color: Colors.white,
                    foreground: AppColors.brand,
                    loading: _sending,
                    onPressed: _commune == null ? null : _submit,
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

/// Type de probleme : tuile avec icone, bordee de bleu quand elle est choisie.
class _TypeTile extends StatelessWidget {
  const _TypeTile({required this.type, required this.selected, required this.onTap});
  final ReportType type;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: Material(
      color: selected ? AppColors.primarySoft : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: selected ? AppColors.primary : Colors.transparent, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      elevation: selected ? 0 : 0,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(type.tileIcon, size: 26, color: AppColors.primary),
              const SizedBox(height: 8),
              Text(type.label(context.l10n), textAlign: TextAlign.center, style: AppText.title.copyWith(fontSize: 13.5, fontWeight: FontWeight.w500, height: 1.3)),
            ],
          ),
        ),
      ),
    ),
  );
}

class _PhotoZone extends StatelessWidget {
  const _PhotoZone({required this.photo, required this.prompt, required this.changeLabel, required this.onTap});
  final XFile? photo;
  final String prompt;
  final String changeLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    if (photo != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: AspectRatio(
          aspectRatio: 1.4,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.file(File(photo!.path), fit: BoxFit.cover, cacheWidth: 1080),
              Positioned(
                right: 14,
                bottom: 14,
                child: Material(
                  color: AppColors.surface,
                  shape: const StadiumBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onTap,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(LucideIcons.camera, size: 19, color: AppColors.primary),
                            const SizedBox(width: 10),
                            Text(changeLabel, style: AppText.title.copyWith(fontSize: 15)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return Semantics(
      button: true,
      label: prompt,
      child: GestureDetector(
        onTap: onTap,
        child: AspectRatio(
          aspectRatio: 1.4,
          child: CustomPaint(
            foregroundPainter: const _DashedBorder(),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: ColoredBox(
                color: AppColors.surface.withValues(alpha: 0.7),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
                        child: const Icon(LucideIcons.camera, size: 32, color: AppColors.primary),
                      ),
                      const SizedBox(height: 14),
                      Text(prompt, textAlign: TextAlign.center, style: AppText.body.copyWith(color: AppColors.primary, fontWeight: FontWeight.w500, fontSize: 14)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder();

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(26));
    final paint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    for (final metric in (Path()..addRRect(rrect)).computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 12) {
        canvas.drawPath(metric.extractPath(d, d + 7), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LocationBox extends StatelessWidget {
  const _LocationBox({required this.commune, required this.state, required this.onModify, required this.onRetry});
  final String? commune;
  final _LocState state;
  final VoidCallback onModify;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final subtitle = switch (state) {
      _LocState.locating => l.reportLocationLocating,
      _LocState.auto => l.reportLocationAuto,
      _LocState.manual => l.reportLocationManual,
      _LocState.unavailable => l.reportLocationUnavailable,
    };
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppRadius.lg), boxShadow: AppShadows.card),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
            child: state == _LocState.locating
                ? const Padding(padding: EdgeInsets.all(18), child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(LucideIcons.mapPin, size: 24, color: AppColors.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(commune == null ? '-' : l.reportPlace(commune!), style: AppText.title.copyWith(fontSize: 16)),
                Text(subtitle, style: AppText.bodyMuted.copyWith(fontSize: 13.5, color: state == _LocState.unavailable ? AppColors.warningText : null)),
              ],
            ),
          ),
          if (state == _LocState.unavailable)
            IconButton(tooltip: l.commonRetry, onPressed: onRetry, icon: const Icon(LucideIcons.refreshCw, size: 18, color: AppColors.primary)),
          TextLinkButton(label: l.reportModify, onPressed: onModify, fontSize: 15),
        ],
      ),
    );
  }
}
