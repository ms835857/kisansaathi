import 'package:flutter/material.dart';

import '../../core/placeholder_screen.dart';
import '../../core/routes.dart';

Future<void> initMandi() async {}

final Map<String, WidgetBuilder> mandiRoutes = {
  Routes.mandi: (_) => const PlaceholderScreen('Mandi rates', 'منڈی کے نرخ'),
};
