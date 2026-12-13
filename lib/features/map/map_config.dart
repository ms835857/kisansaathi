import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

const mapDefaultCenter = LatLng(33.6844, 73.0479);
const mapDefaultZoom = 11.0;
const mapUserLocationZoom = 15.0;
const mapLocationSettings = LocationSettings(
  accuracy: LocationAccuracy.medium,
  timeLimit: Duration(seconds: 12),
);
const mapMaxZoom = 19.0;
const mapTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
const mapCopyrightUrl = 'https://www.openstreetmap.org/copyright';
const mapApplicationId = 'pk.edu.au.kisansaathi';

const mapRoutingHost = 'routing.openstreetmap.de';
const mapRouteTimeout = Duration(seconds: 15);
const mapFixUrl = 'https://www.openstreetmap.org/fixthemap';
