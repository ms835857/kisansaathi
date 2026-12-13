import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/farm_ui.dart';
import '../../core/language.dart';
import '../settings/settings_urdu_theme.dart';
import 'experts_config.dart';

class ExpertDetailScreen extends StatelessWidget {
  const ExpertDetailScreen({super.key, required this.expert});

  final Map<String, Object?> expert;

  Future<void> _openContact(
    BuildContext context,
    Uri? uri,
    String unavailable,
    String failed,
  ) async {
    if (uri == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(unavailable)));
      return;
    }

    // Android chooses the installed app that handles the link.
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } on PlatformException {
      // The platform can throw when the link has no suitable handler.
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failed)));
  }

  @override
  Widget build(BuildContext context) {
    final phone = expert['phone'] as String;
    final unavailable = tr(
      context,
      'This contact has no usable number.',
      'اس رابطے کا نمبر قابلِ استعمال نہیں ہے۔',
    );
    final failed = tr(
      context,
      'Could not open the contact link.',
      'رابطے کا لنک نہیں کھل سکا۔',
    );
    final callUrl = Uri(scheme: 'tel', path: phone);
    final sourceUrl = Uri.parse(expertsDirectoryUrl);

    return SettingsUrduTheme(
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            tr(context, expert['nameEn'] as String, expert['nameUr'] as String),
          ),
        ),
        body: FarmList(
          children: [
            const Card(
              color: leaf,
              child: Padding(
                padding: EdgeInsets.all(26),
                child: Icon(Icons.person, color: forest, size: 55),
              ),
            ),
            ListTile(
              title: Text(tr(context, 'Specialty', 'مہارت')),
              subtitle: Text(
                tr(
                  context,
                  expert['specialityEn'] as String,
                  expert['specialityUr'] as String,
                ),
              ),
            ),
            ListTile(
              title: Text(tr(context, 'City', 'شہر')),
              subtitle: Text(
                tr(
                  context,
                  expert['cityEn'] as String,
                  expert['cityUr'] as String,
                ),
              ),
            ),
            ListTile(
              title: Text(tr(context, 'Phone', 'فون')),
              subtitle: Text(
                phone,
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.left,
              ),
            ),
            FilledButton(
              onPressed: () =>
                  _openContact(context, callUrl, unavailable, failed),
              child: Text(tr(context, 'Call', 'کال کریں')),
            ),
            OutlinedButton(
              onPressed: () =>
                  _openContact(context, sourceUrl, unavailable, failed),
              child: Text(tr(context, 'Official directory', 'سرکاری فہرست')),
            ),
          ],
        ),
      ),
    );
  }
}
