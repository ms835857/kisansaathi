import 'package:flutter/material.dart';

import '../../core/routes.dart';
import 'weather_screen.dart';

Future<void> initWeather() async {}

final Map<String, WidgetBuilder> weatherRoutes = {
  Routes.weather: (_) => const WeatherScreen(),
};
