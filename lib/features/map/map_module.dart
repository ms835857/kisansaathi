import 'package:flutter/material.dart';

import '../../core/placeholder_screen.dart';
import '../../core/routes.dart';

Future<void> initMap() async {}

final Map<String, WidgetBuilder> mapRoutes = {
  Routes.map: (_) => const PlaceholderScreen('Map', 'نقشہ'),
};
