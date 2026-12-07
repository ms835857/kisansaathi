import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import '../../core/language.dart';
import '../../core/routes.dart';

Future<void> initSettings() async {}

final Map<String, WidgetBuilder> settingsRoutes = {
  Routes.settings: (_) => const SettingsScreen(),
};

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final language = context.watch<LanguageState>();
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'Settings', 'ترتیبات'))),
      body: Column(children: [
        ListTile(title: Text(tr(context, 'Sample screen. Feature coming soon.',
            'نمونہ اسکرین۔ فیچر جلد آئے گا۔'))),
        SwitchListTile(
          title: Text(tr(context, 'Urdu', 'اردو')),
          value: language.isUrdu,
          onChanged: language.setUrdu,
        ),
      ]),
    );
  }
}
