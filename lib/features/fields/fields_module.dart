import 'package:flutter/material.dart';

import '../../core/placeholder_screen.dart';
import '../../core/routes.dart';

Future<void> initFields() async {}

final Map<String, WidgetBuilder> fieldsRoutes = {
  Routes.fields: (_) => const PlaceholderScreen('Fields', 'کھیت'),
  Routes.cropGuide: (_) => const PlaceholderScreen('Crop guide', 'فصل کی رہنمائی'),
};
