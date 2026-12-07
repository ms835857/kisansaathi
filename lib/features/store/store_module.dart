import 'package:flutter/material.dart';

import '../../core/placeholder_screen.dart';
import '../../core/routes.dart';

Future<void> initStore() async {}

final Map<String, WidgetBuilder> storeRoutes = {
  Routes.store: (_) => const PlaceholderScreen('Store', 'دکان'),
};
