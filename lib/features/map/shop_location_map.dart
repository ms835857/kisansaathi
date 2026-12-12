import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/language.dart';
import 'map_config.dart';

class ShopLocationMap extends StatelessWidget {
  const ShopLocationMap({super.key, required this.places});

  final List<Map<String, Object?>> places;

  Future<void> _openCredit(BuildContext context, String failure) async {
    try {
      if (await launchUrl(
        Uri.parse(mapCopyrightUrl),
        mode: LaunchMode.externalApplication,
      )) {
        return;
      }
    } on PlatformException {
      // Android can fail when no browser is available.
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(failure)));
  }

  @override
  Widget build(BuildContext context) {
    final markers = <Marker>[];
    for (final place in places) {
      final lat = place['lat'] as num?;
      final lng = place['lng'] as num?;
      // Addresses without a verified coordinate stay in the offline list.
      if (lat == null || lng == null) continue;

      final isAdviceOffice = place['type'] == 'expert';
      markers.add(
        Marker(
          point: LatLng(lat.toDouble(), lng.toDouble()),
          width: 36,
          height: 36,
          child: Tooltip(
            message: tr(
              context,
              place['nameEn'] as String,
              place['nameUr'] as String,
            ),
            child: CircleAvatar(
              backgroundColor: isAdviceOffice
                  ? Colors.indigo.shade900
                  : Colors.green.shade900,
              foregroundColor: Colors.white,
              child: Icon(
                isAdviceOffice ? Icons.agriculture : Icons.storefront,
              ),
            ),
          ),
        ),
      );
    }

    final creditFailure = tr(
      context,
      'Could not open the map credits.',
      'نقشے کے حقوق کی معلومات نہیں کھل سکیں۔',
    );
    return FlutterMap(
      options: MapOptions(
        initialCenter: mapDefaultCenter,
        initialZoom: mapDefaultZoom,
        maxZoom: mapMaxZoom,
        initialCameraFit: markers.length > 1
            ? CameraFit.coordinates(
                coordinates: [for (final marker in markers) marker.point],
                padding: const EdgeInsets.all(40),
              )
            : null,
      ),
      children: [
        TileLayer(
          urlTemplate: mapTileUrl,
          userAgentPackageName: mapApplicationId,
          maxNativeZoom: mapMaxZoom.toInt(),
          panBuffer: 0,
        ),
        MarkerLayer(markers: markers),
        Align(
          alignment: Alignment.bottomRight,
          child: Material(
            color: Theme.of(context).colorScheme.surface,
            child: InkWell(
              onTap: () => _openCredit(context, creditFailure),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Text(
                  tr(
                    context,
                    '© OpenStreetMap contributors',
                    '© OpenStreetMap کے معاونین',
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
