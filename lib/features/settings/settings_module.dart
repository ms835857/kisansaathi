import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import '../../core/farm_ui.dart';
import '../../core/language.dart';
import '../../core/routes.dart';
import 'settings_config.dart';
import 'settings_urdu_theme.dart';

Future<void> initSettings() async {
  await Hive.openBox<bool>(settingsBox);
  final font = FontLoader(settingsUrduFontFamily)
    ..addFont(rootBundle.load(settingsUrduFontAsset));
  await font.load();
}

// The app's existing language provider can use this factory at startup.
LanguageState createSavedLanguageState() {
  final isUrdu = Hive.box<bool>(settingsBox).get(settingsUrduKey) ?? false;
  return LanguageState()..setUrdu(isUrdu);
}

final Map<String, WidgetBuilder> settingsRoutes = {
  Routes.settings: (_) => const SettingsScreen(),
};

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _saving = false;

  Future<void> _saveLanguage(bool isUrdu, String failure) async {
    final language = context.read<LanguageState>();
    setState(() => _saving = true);
    try {
      await Hive.box<bool>(settingsBox).put(settingsUrduKey, isUrdu);
      if (mounted) language.setUrdu(isUrdu);
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failure)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final language = context.watch<LanguageState>();
    final failure = tr(
      context,
      'Could not save the language.',
      'زبان محفوظ نہیں ہو سکی۔',
    );
    return SettingsUrduTheme(
      child: PopScope(
        canPop: !_saving,
        child: Scaffold(
          appBar: AppBar(title: Text(tr(context, 'Settings', 'ترتیبات'))),
          body: FarmList(
            children: [
              FarmHeading(
                tr(context, 'App language', 'ایپ کی زبان'),
                detail: tr(
                  context,
                  'Choose the language you want to use.',
                  'اپنی پسند کی زبان منتخب کریں۔',
                ),
              ),
              for (final option in [false, true])
                Card(
                  child: ListTile(
                    leading: Icon(
                      language.isUrdu == option
                          ? Icons.check_circle
                          : Icons.language,
                    ),
                    title: Text(
                      option
                          ? tr(context, 'Urdu', 'اردو')
                          : tr(context, 'English', 'انگریزی'),
                    ),
                    trailing: language.isUrdu == option
                        ? Text(tr(context, 'Selected', 'منتخب'))
                        : null,
                    enabled: !_saving,
                    onTap: language.isUrdu == option
                        ? null
                        : () => _saveLanguage(option, failure),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
