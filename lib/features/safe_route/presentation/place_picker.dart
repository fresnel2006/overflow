import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/services/geocoding_service.dart';
import '../../../core/services/location_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../domain/saved_trip.dart';

/// Nom lisible d'une adresse : "Rue, Commune" ou le libelle seul.
String placeLabel(Place p) => p.commune == null || p.name == p.commune!.name ? p.name : '${p.name}, ${p.commune!.name}';

/// Position actuelle nommee par son adresse (ou "Ma position" sans adresse).
Future<NamedPoint> currentNamedPoint(WidgetRef ref, String fallbackName) async {
  final p = await ref.read(locationServiceProvider).current();
  final place = await ref.read(geocodingServiceProvider).reverse(p.lat, p.lon);
  return NamedPoint(place == null ? fallbackName : placeLabel(place), GeoPoint(p.lat, p.lon));
}

/// Choix d'un lieu : recherche d'adresse a Abidjan, ou position actuelle.
Future<NamedPoint?> showPlacePicker(BuildContext context, {required String title, bool offerMyPosition = true}) => showModalBottomSheet<NamedPoint>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _PlacePicker(title: title, offerMyPosition: offerMyPosition),
);

class _PlacePicker extends ConsumerStatefulWidget {
  const _PlacePicker({required this.title, required this.offerMyPosition});
  final String title;
  final bool offerMyPosition;

  @override
  ConsumerState<_PlacePicker> createState() => _PlacePickerState();
}

class _PlacePickerState extends ConsumerState<_PlacePicker> {
  final _query = TextEditingController();
  Timer? _debounce;
  var _results = <Place>[];
  var _searching = false;
  var _locating = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    _debounce?.cancel();
    if (text.trim().length < 3) {
      setState(() => _results = []);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      setState(() => _searching = true);
      final found = await ref.read(geocodingServiceProvider).search(text.trim());
      if (mounted) {
        setState(() {
          _results = found;
          _searching = false;
        });
      }
    });
  }

  Future<void> _useMyPosition() async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    setState(() => _locating = true);
    try {
      nav.pop(await currentNamedPoint(ref, l.routeMyPosition));
    } on LocationException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.reason == LocationFailure.unavailable ? l.mapLocationError : l.mapLocationDenied)));
      if (mounted) setState(() => _locating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final typed = _query.text.trim().length >= 3;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.8,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(padding: const EdgeInsets.fromLTRB(20, 4, 20, 12), child: Text(widget.title, style: AppText.h3)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _query,
                autofocus: true,
                onChanged: _onChanged,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: l.routeSearchHint,
                  prefixIcon: const Icon(LucideIcons.search, size: 20),
                  suffixIcon: _searching ? const Padding(padding: EdgeInsets.all(14), child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))) : null,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
                children: [
                  if (widget.offerMyPosition)
                    ListTile(
                      leading: _locating
                          ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(LucideIcons.locateFixed, color: AppColors.primary),
                      title: Text(l.routeMyPosition, style: AppText.title.copyWith(color: AppColors.primary)),
                      onTap: _locating ? null : _useMyPosition,
                    ),
                  for (final (i, p) in _results.indexed) ...[
                    if (i > 0 || widget.offerMyPosition) const CardDivider(),
                    ListTile(
                      leading: const Icon(LucideIcons.mapPin, color: AppColors.textSecondary),
                      title: Text(p.name, style: AppText.title.copyWith(fontSize: 15)),
                      subtitle: Text(p.address, style: AppText.bodyMuted.copyWith(fontSize: 13)),
                      onTap: () => Navigator.pop(context, NamedPoint(placeLabel(p), GeoPoint(p.lat, p.lon))),
                    ),
                  ],
                  if (typed && !_searching && _results.isEmpty)
                    Padding(padding: const EdgeInsets.all(20), child: Text(l.routeNoResult, textAlign: TextAlign.center, style: AppText.bodyMuted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
