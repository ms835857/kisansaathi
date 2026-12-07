import 'package:flutter/material.dart';

import '../../core/placeholder_screen.dart';
import '../../core/routes.dart';

Future<void> initSchedule() async {}

final Map<String, WidgetBuilder> scheduleRoutes = {
  Routes.schedule: (_) => const PlaceholderScreen('Schedule', 'شیڈول'),
};
