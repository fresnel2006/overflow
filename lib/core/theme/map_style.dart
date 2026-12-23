import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

/// Fonds de carte Overflow.
///
/// Avec un jeton Mapbox : Mapbox (satellite avec les rues, ou plan clair). Sans jeton : Esri.
/// Le plan clair passe dans un filtre qui lui donne les couleurs d'Overflow : eau bleu nuit,
/// terre gris bleu tres clair, rues blanches.
enum MapLook { satellite, light }

const _userAgent = 'ci.esatic.overflow';

/// Calque des tuiles, a placer en premier dans [FlutterMap.children].
Widget overflowTileLayer({required String mapboxToken, required MapLook look}) {
  final mapbox = mapboxToken.isNotEmpty;
  return switch (look) {
    MapLook.satellite => mapbox
        ? TileLayer(
            urlTemplate: 'https://api.mapbox.com/styles/v1/mapbox/satellite-streets-v12/tiles/256/{z}/{x}/{y}{r}?access_token={token}',
            additionalOptions: {'token': mapboxToken},
            userAgentPackageName: _userAgent,
            retinaMode: true,
            maxNativeZoom: 20,
          )
        : TileLayer(urlTemplate: 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}', userAgentPackageName: _userAgent, maxNativeZoom: 19),
    MapLook.light => TileLayer(
        urlTemplate: mapbox ? 'https://api.mapbox.com/styles/v1/mapbox/light-v11/tiles/256/{z}/{x}/{y}{r}?access_token={token}' : _esriLightUrl,
        additionalOptions: mapbox ? {'token': mapboxToken} : const {},
        userAgentPackageName: _userAgent,
        retinaMode: mapbox,
        maxNativeZoom: mapbox ? 20 : _esriLightMaxZoom,
        tileBuilder: (context, tile, _) => ColorFiltered(colorFilter: mapbox ? _mapboxLightFilter : _esriLightFilter, child: tile),
      ),
  };
}

/// Mention des sources, a afficher sur chaque carte.
String mapAttribution(String mapboxToken) => mapboxToken.isNotEmpty ? '© Mapbox, OpenStreetMap' : '© Esri, OpenStreetMap';

/// Plan clair d'Esri (secours sans jeton Mapbox).
const _esriLightUrl = 'https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{z}/{y}/{x}';
const _esriLightMaxZoom = 16;

/// Esri : l'eau (208, 207, 212) devient 1A3A5C et la terre (239, 239, 239) E8EFF4.
const _esriLightFilter = ColorFilter.matrix(<double>[
  0.6331, 8.4845, -3.1530, 0, -1193.55, //
  0.3372, 8.2263, -3.4331, 0, -987.16, //
  0.8726, 4.8329, -1.1001, 0, -856.69, //
  0, 0, 0, 1, 0,
]);

/// Mapbox Light : selon la luminosite, l'eau (environ 210) devient 1A3A5C et la terre (environ 244) E8EFF4 ;
/// les rues, plus claires, restent blanches.
const _mapboxLightFilter = ColorFilter.matrix(<double>[
  1.2881, 4.3333, 0.4374, 0, -1246.35, //
  1.1318, 3.8074, 0.3844, 0, -1059.94, //
  0.9504, 3.1974, 0.3228, 0, -846.82, //
  0, 0, 0, 1, 0,
]);
