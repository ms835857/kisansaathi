import 'package:flutter/material.dart';
import 'package:hive_ce/hive.dart';

import '../../core/routes.dart';
import '../../core/services.dart';
import 'weather_config.dart';
import 'weather_screen.dart';
import 'weather_service.dart';

Future<void> initWeather() async {
  await Hive.openBox(weatherBoxName);
  // Replace the fake service once the weather Hive box is ready.
  Services.weather = OpenMeteoWeatherService();
}

final Map<String, WidgetBuilder> weatherRoutes = {
  Routes.weather: (_) => const WeatherScreen(),
};
