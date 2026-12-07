import 'package:flutter/material.dart';

import '../../core/placeholder_screen.dart';
import '../../core/routes.dart';

Future<void> initAuth() async {}

final Map<String, WidgetBuilder> authRoutes = {
  Routes.login: (_) => const PlaceholderScreen('Login', 'لاگ ان'),
};
