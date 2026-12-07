import 'package:flutter/material.dart';

import '../../core/placeholder_screen.dart';
import '../../core/routes.dart';

Future<void> initVoice() async {}

final Map<String, WidgetBuilder> voiceRoutes = {
  Routes.voice: (_) => const PlaceholderScreen('Voice', 'آواز'),
};
