import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/language.dart';
import 'settings_config.dart';

class SettingsUrduTheme extends StatelessWidget {
  const SettingsUrduTheme({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!context.watch<LanguageState>().isUrdu) return child;

    final theme = Theme.of(context);
    // Apply the bundled font on AIn ul Noor's routes without editing app-wide setup.
    return Theme(
      data: theme.copyWith(
        textTheme: theme.textTheme.apply(fontFamily: settingsUrduFontFamily),
        primaryTextTheme: theme.primaryTextTheme.apply(
          fontFamily: settingsUrduFontFamily,
        ),
      ),
      child: child,
    );
  }
}
