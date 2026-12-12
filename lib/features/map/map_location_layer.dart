import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../core/language.dart';
import 'map_config.dart';

class MapLocationLayer extends StatefulWidget {
  const MapLocationLayer({super.key});

  @override
  State<MapLocationLayer> createState() => _MapLocationLayerState();
}

class _MapLocationLayerState extends State<MapLocationLayer> {
  LatLng? _position;
  bool _locating = false;

  Future<LatLng?> _readPosition() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        return null;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: mapLocationSettings,
      );
      return LatLng(position.latitude, position.longitude);
    } on Exception {
      // Location can become unavailable or time out after permission is granted.
      return null;
    }
  }

  Future<void> _locate(MapController controller, String fallbackMessage) async {
    setState(() => _locating = true);
    final position = await _readPosition();
    if (!mounted) return;

    setState(() {
      _locating = false;
      _position = position;
    });
    if (position == null) {
      controller.move(mapDefaultCenter, mapDefaultZoom);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(fallbackMessage)));
      return;
    }
    controller.move(position, mapUserLocationZoom);
  }

  @override
  Widget build(BuildContext context) {
    final controller = MapController.of(context);
    final position = _position;
    final fallbackMessage = tr(
      context,
      'Location unavailable. Showing Islamabad.',
      'آپ کا مقام دستیاب نہیں۔ اسلام آباد دکھایا جا رہا ہے۔',
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        if (position != null)
          IgnorePointer(
            child: MarkerLayer(
              markers: [
                Marker(
                  point: position,
                  width: 24,
                  height: 24,
                  child: Semantics(
                    label: tr(context, 'Your location', 'آپ کا مقام'),
                    child: const CircleAvatar(
                      backgroundColor: Colors.white,
                      child: Icon(Icons.circle, size: 16, color: Colors.blue),
                    ),
                  ),
                ),
              ],
            ),
          ),
        PositionedDirectional(
          top: 8,
          end: 8,
          child: IconButton.filledTonal(
            tooltip: tr(context, 'My location', 'میرا مقام'),
            onPressed: _locating
                ? null
                : () => _locate(controller, fallbackMessage),
            icon: _locating
                ? SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      semanticsLabel: tr(
                        context,
                        'Finding your location',
                        'آپ کا مقام تلاش کیا جا رہا ہے',
                      ),
                    ),
                  )
                : const Icon(Icons.my_location),
          ),
        ),
      ],
    );
  }
}
