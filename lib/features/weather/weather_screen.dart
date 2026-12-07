import 'package:flutter/material.dart';

import '../../core/language.dart';
import 'weather_config.dart';
import 'weather_location.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  WeatherLocation? _location;

  @override
  void initState() {
    super.initState();
    _loadLocation();
  }

  Future<void> _loadLocation() async {
    final location = await getWeatherLocation();
    // The user may close this screen before GPS answers.
    if (!mounted) return;
    setState(() => _location = location);
  }

  String _message(BuildContext context, WeatherLocation location) {
    switch (location.status) {
      case LocationStatus.current:
        return tr(
          context,
          'Using your current location.',
          'آپ کا موجودہ مقام استعمال ہو رہا ہے۔',
        );
      case LocationStatus.permissionDenied:
        return tr(
          context,
          'Location permission is denied. Showing weather for $defaultLocationNameEn.',
          'مقام کی اجازت نہیں دی گئی۔ $defaultLocationNameUr کا موسم دکھایا جا رہا ہے۔',
        );
      case LocationStatus.serviceOff:
        return tr(
          context,
          'Location is off. Showing weather for $defaultLocationNameEn.',
          'مقام کی سروس بند ہے۔ $defaultLocationNameUr کا موسم دکھایا جا رہا ہے۔',
        );
      case LocationStatus.failed:
        return tr(
          context,
          'Could not get your location. Showing weather for $defaultLocationNameEn.',
          'آپ کا مقام حاصل نہیں ہو سکا۔ $defaultLocationNameUr کا موسم دکھایا جا رہا ہے۔',
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final location = _location;
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'Weather', 'موسم'))),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: location == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(tr(
                    context,
                    'Getting your location...',
                    'آپ کا مقام حاصل کیا جا رہا ہے...',
                  )),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(_message(context, location)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Coordinates prove which location later weather requests use.
                  Text(
                    '${location.latitude.toStringAsFixed(4)}, '
                    '${location.longitude.toStringAsFixed(4)}',
                  ),
                ],
              ),
      ),
    );
  }
}
