import 'package:flutter/material.dart';

import '../../core/routes.dart';
import 'mandi_screen.dart';

Future<void> initMandi() async {}

final Map<String, WidgetBuilder> mandiRoutes = {
  Routes.mandi: (_) => const MandiScreen(),
};
