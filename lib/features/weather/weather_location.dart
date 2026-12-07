import 'package:geolocator/geolocator.dart';

import 'weather_config.dart';

// The screen needs the reason, not only the coordinates, to show the right message.
enum LocationStatus { current, permissionDenied, serviceOff, failed }

class WeatherLocation {
  final double latitude;
  final double longitude;
  final LocationStatus status;

  const WeatherLocation(this.latitude, this.longitude, this.status);
}

WeatherLocation _islamabad(LocationStatus status) =>
    WeatherLocation(defaultLatitude, defaultLongitude, status);

// No UI here, so later weather steps can reuse the location without a screen.
Future<WeatherLocation> getWeatherLocation() async {
  try {
    // Location off is not a permission problem, so we keep a separate reason.
    if (!await Geolocator.isLocationServiceEnabled()) {
      return _islamabad(LocationStatus.serviceOff);
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    // deniedForever cannot be requested again, so both cases fall back.
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return _islamabad(LocationStatus.permissionDenied);
    }

    // A time limit stops the screen waiting forever when GPS is weak.
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 10),
      ),
    );
    return WeatherLocation(
      position.latitude,
      position.longitude,
      LocationStatus.current,
    );
  } catch (_) {
    // GPS can fail indoors even after permission is granted.
    return _islamabad(LocationStatus.failed);
  }
}
