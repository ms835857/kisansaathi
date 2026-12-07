import 'package:flutter/material.dart';

import '../../core/placeholder_screen.dart';
import '../../core/routes.dart';

Future<void> initWeather() async {}

final Map<String, WidgetBuilder> weatherRoutes = {
  Routes.weather: (_) => const PlaceholderScreen('Weather', 'موسم'),
};
