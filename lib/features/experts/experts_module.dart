import 'package:flutter/material.dart';

import '../../core/placeholder_screen.dart';
import '../../core/routes.dart';

Future<void> initExperts() async {}

final Map<String, WidgetBuilder> expertsRoutes = {
  Routes.experts: (_) => const PlaceholderScreen('Experts', 'ماہرین'),
};
