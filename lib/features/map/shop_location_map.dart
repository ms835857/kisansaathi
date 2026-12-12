import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/language.dart';
import 'map_config.dart';
import 'map_location_layer.dart';

class ShopLocationMap extends StatelessWidget {
  const ShopLocationMap({super.key, required this.places});

  final List<Map<String, Object?>> places;

  Future<void> _openLink(BuildContext context, Uri uri, String failure) async {
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } on PlatformException {
      // Android can fail when no installed app handles the link.
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(failure)));
  }

  Future<void> _showPlace(
    BuildContext context,
    Map<String, Object?> place,
    LatLng point,
    String failure,
  ) async {
    final directions = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(
          tr(context, place['nameEn'] as String, place['nameUr'] as String),
        ),
        content: Text(
          tr(
            context,
            place['addressEn'] as String,
            place['addressUr'] as String,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(tr(context, 'Close', 'بند کریں')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(tr(context, 'Directions', 'راستہ دیکھیں')),
          ),
        ],
      ),
    );
    if (directions != true || !context.mounted) return;

    // Use a coordinate search so the maps app can select the destination.
    final uri = Uri(
      scheme: 'geo',
      path: '0,0',
      query: 'q=${point.latitude},${point.longitude}',
    );
    await _openLink(context, uri, failure);
  }

  @override
  Widget build(BuildContext context) {
    final directionsFailure = tr(
      context,
      'Could not open directions.',
      'راستہ نہیں کھل سکا۔',
    );
    final markers = <Marker>[];
    for (final place in places) {
      final lat = place['lat'] as num?;
      final lng = place['lng'] as num?;
      // Addresses without a verified coordinate stay in the offline list.
      if (lat == null || lng == null) continue;

      final isAdviceOffice = place['type'] == 'expert';
      final point = LatLng(lat.toDouble(), lng.toDouble());
      markers.add(
        Marker(
          point: point,
          width: 36,
          height: 36,
          child: Tooltip(
            message: tr(
              context,
              place['nameEn'] as String,
              place['nameUr'] as String,
            ),
            child: Semantics(
              button: true,
              child: GestureDetector(
                onTap: () =>
                    _showPlace(context, place, point, directionsFailure),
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
        const MapLocationLayer(),
        Align(
          alignment: Alignment.bottomRight,
          child: Material(
            color: Theme.of(context).colorScheme.surface,
            child: InkWell(
              onTap: () =>
                  _openLink(context, Uri.parse(mapCopyrightUrl), creditFailure),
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
