import 'package:flutter/material.dart';

import '../../core/routes.dart';
import 'disease_screen.dart';

Future<void> initDisease() async {}

final Map<String, WidgetBuilder> diseaseRoutes = {
  Routes.scan: (_) => const DiseaseScreen(),
};
