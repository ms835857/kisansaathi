import 'package:flutter/material.dart';

import '../../core/routes.dart';
import 'voice_screen.dart';

Future<void> initVoice() async {}

final Map<String, WidgetBuilder> voiceRoutes = {
  Routes.voice: (_) => const VoiceScreen(),
};
