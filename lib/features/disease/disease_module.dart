import 'package:flutter/material.dart';

import '../../core/placeholder_screen.dart';
import '../../core/routes.dart';

Future<void> initDisease() async {}

final Map<String, WidgetBuilder> diseaseRoutes = {
  Routes.scan: (_) => const PlaceholderScreen('Disease scan', 'بیماری کی جانچ'),
};
