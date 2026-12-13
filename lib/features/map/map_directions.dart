import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../../core/farm_ui.dart';
import '../../core/language.dart';
import 'map_config.dart';
import 'map_place_details.dart';

typedef ShopRoute = ({List<LatLng> points, double km, int minutes});

Future<ShopRoute> loadShopRoute(LatLng destination) async {
  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission != LocationPermission.always &&
      permission != LocationPermission.whileInUse) {
    throw const PermissionDeniedException('Location permission denied.');
  }
  final start = await Geolocator.getCurrentPosition(
    locationSettings: mapLocationSettings,
  );
  final coords =
      '${start.longitude},${start.latitude};'
      '${destination.longitude},${destination.latitude}';
  final url = Uri.https(
    mapRoutingHost,
    '/routed-car/route/v1/driving/$coords',
    {'overview': 'full', 'geometries': 'geojson'},
  );
  final response = await http
      .get(url, headers: {'User-Agent': '$mapApplicationId/1.0'})
      .timeout(mapRouteTimeout);
  if (response.statusCode != 200) {
    throw const FormatException('Route unavailable.');
  }
  final routes = (jsonDecode(response.body) as Map)['routes'] as List?;
  if (routes == null || routes.isEmpty) {
    throw const FormatException('No driving route.');
  }
  final route = routes.first as Map;
  final coordinates = (route['geometry'] as Map)['coordinates'] as List;
  final points = [
    for (final pair in coordinates)
      LatLng((pair[1] as num).toDouble(), (pair[0] as num).toDouble()),
  ];
  if (points.length < 2) throw const FormatException('Incomplete route.');
  return (
    points: points,
    km: (route['distance'] as num) / 1000,
    minutes: ((route['duration'] as num) / 60).ceil(),
  );
}

class ShopDirections extends StatefulWidget {
  const ShopDirections({super.key, required this.point, required this.name});
  final LatLng point;
  final String name;

  @override
  State<ShopDirections> createState() => _ShopDirectionsState();
}

class _ShopDirectionsState extends State<ShopDirections> {
  late Future<ShopRoute> _route = loadShopRoute(widget.point);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.name)),
    body: FutureBuilder<ShopRoute>(
      future: _route,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final route = snapshot.data;
        if (route == null) {
          return FarmList(
            children: [
              FarmNotice(
                tr(
                  context,
                  'Driving route unavailable',
                  'گاڑی کا راستہ دستیاب نہیں',
                ),
                detail: tr(
                  context,
                  'Enable location and connect to the internet.',
                  'مقام کی اجازت دیں اور انٹرنیٹ سے منسلک ہوں۔',
                ),
                warning: true,
              ),
              OutlinedButton(
                onPressed: () =>
                    setState(() => _route = loadShopRoute(widget.point)),
                child: Text(tr(context, 'Try again', 'دوبارہ کوشش کریں')),
              ),
            ],
          );
        }
        final km = route.km.toStringAsFixed(1);
        return Column(
          children: [
            ListTile(
              leading: const Icon(Icons.directions_car),
              title: Text(
                tr(
                  context,
                  '$km km · about ${route.minutes} min',
                  '$km کلومیٹر · تقریباً ${route.minutes} منٹ',
                ),
              ),
            ),
            Expanded(
              child: FlutterMap(
                options: MapOptions(
                  initialCameraFit: CameraFit.coordinates(
                    coordinates: route.points,
                    padding: const EdgeInsets.all(36),
                    maxZoom: mapUserLocationZoom,
                  ),
                  maxZoom: mapMaxZoom,
                ),
                children: [
                  TileLayer(
                    urlTemplate: mapTileUrl,
                    userAgentPackageName: mapApplicationId,
                    maxNativeZoom: mapMaxZoom.toInt(),
                  ),
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: route.points,
                        strokeWidth: 5,
                        color: forest,
                      ),
                    ],
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: route.points.first,
                        child: const Icon(Icons.my_location, color: forest),
                      ),
                      Marker(
                        point: widget.point,
                        child: const Icon(
                          Icons.location_pin,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                TextButton(
                  onPressed: () => _open(mapCopyrightUrl),
                  child: Text(
                    tr(
                      context,
                      '© OpenStreetMap contributors',
                      '© اوپن اسٹریٹ میپ کے معاونین',
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => _open(mapFixUrl),
                  child: Text(tr(context, 'Fix the map', 'نقشہ درست کریں')),
                ),
              ],
            ),
          ],
        );
      },
    ),
  );

  void _open(String url) => openMapLink(
    context,
    Uri.parse(url),
    tr(context, 'Could not open link.', 'لنک نہیں کھل سکا۔', listen: false),
  );
}
