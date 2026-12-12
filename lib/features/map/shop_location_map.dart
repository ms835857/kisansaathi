import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/language.dart';
import 'map_config.dart';
import 'map_location_layer.dart';
import 'map_place_details.dart';

LatLng? mapPointForPlace(Map<String, Object?> place) {
  final lat = place['lat'] as num?;
  final lng = place['lng'] as num?;
  return lat == null || lng == null
      ? null
      : LatLng(lat.toDouble(), lng.toDouble());
}

class ShopLocationMap extends StatelessWidget {
  const ShopLocationMap({super.key, required this.places, this.focus});

  final List<Map<String, Object?>> places;
  final LatLng? focus;

  @override
  Widget build(BuildContext context) {
    final markers = <Marker>[];
    for (final place in places) {
      final point = mapPointForPlace(place);
      // Addresses without a verified coordinate stay in the offline list.
      if (point == null) continue;

      final isAdviceOffice = place['type'] == 'expert';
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
                onTap: () => showMapPlaceDetails(context, place, point),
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
        initialCenter: focus ?? mapDefaultCenter,
        initialZoom: focus == null ? mapDefaultZoom : mapUserLocationZoom,
        maxZoom: mapMaxZoom,
        initialCameraFit: focus == null && markers.length > 1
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
              onTap: () => openMapLink(
                context,
                Uri.parse(mapCopyrightUrl),
                creditFailure,
              ),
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
