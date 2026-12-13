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

  String? _internationalNumber(String phone) {
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    final national = digits.length == 10
        ? digits
        : digits.replaceFirst(
            RegExp('^(00$expertsCountryCode|$expertsCountryCode|0)'),
            '',
          );
    // A placeholder number should never reach the phone or WhatsApp app.
    if (!RegExp(r'^[1-9][0-9]{9}$').hasMatch(national)) return null;
    return '$expertsCountryCode$national';
  }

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
    final number = _internationalNumber(phone);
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
    final callUrl = number == null
        ? null
        : Uri(scheme: 'tel', path: '+$number');
    final whatsappUrl = number == null
        ? null
        : Uri.https(expertsWhatsAppHost, '/$number');

    return SettingsUrduTheme(
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            tr(context, expert['nameEn'] as String, expert['nameUr'] as String),
          ),
        ),
        body: FarmList(
          children: [
            FarmNotice(
              tr(context, 'Sample contact', 'نمونہ رابطہ'),
              warning: true,
            ),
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
                  _openContact(context, whatsappUrl, unavailable, failed),
              child: Text(tr(context, 'WhatsApp', 'واٹس ایپ')),
            ),
          ],
        ),
      ),
    );
  }
}
