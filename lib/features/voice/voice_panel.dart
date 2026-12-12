import 'package:flutter/material.dart';

import '../../core/language.dart';
import '../../core/routes.dart';
import '../settings/settings_urdu_theme.dart';

enum VoicePhase {
  idle,
  starting,
  listening,
  finishing,
  noMatch,
  unavailable,
  localeMissing,
}

class VoicePanel extends StatelessWidget {
  const VoicePanel({
    super.key,
    required this.phase,
    required this.words,
    required this.onStart,
    required this.onStop,
    required this.onOpen,
  });

  final VoicePhase phase;
  final String words;
  final VoidCallback onStart;
  final VoidCallback onStop;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final listening = phase == VoicePhase.listening;
    final busy = phase == VoicePhase.starting || phase == VoicePhase.finishing;
    final message = switch (phase) {
      VoicePhase.starting => tr(
        context,
        'Starting microphone…',
        'مائیک شروع ہو رہا ہے…',
      ),
      VoicePhase.listening => tr(context, 'Listening…', 'سن رہا ہے…'),
      VoicePhase.finishing => tr(
        context,
        'Checking command…',
        'حکم دیکھا جا رہا ہے…',
      ),
      VoicePhase.noMatch => tr(
        context,
        'No matching command. Choose a screen below.',
        'کوئی مماثل حکم نہیں ملا۔ نیچے سے اسکرین منتخب کریں۔',
      ),
      VoicePhase.unavailable => tr(
        context,
        'Speech recognition is unavailable. Choose a screen below.',
        'آواز کی شناخت دستیاب نہیں۔ نیچے سے اسکرین منتخب کریں۔',
      ),
      VoicePhase.localeMissing => tr(
        context,
        'Speech for the selected language is unavailable on this phone.',
        'اس فون پر منتخب زبان کی آواز کی شناخت دستیاب نہیں۔',
      ),
      VoicePhase.idle => tr(
        context,
        'Say a command such as “weather” or choose a screen below.',
        '”موسم“ جیسا حکم بولیں یا نیچے سے اسکرین منتخب کریں۔',
      ),
    };
    final labels = {
      Routes.weather: tr(context, 'Weather', 'موسم'),
      Routes.mandi: tr(context, 'Mandi rates', 'منڈی کے نرخ'),
      Routes.cropGuide: tr(context, 'Wheat crop guide', 'گندم کی رہنمائی'),
      Routes.scan: tr(context, 'Scan', 'جانچ'),
      Routes.experts: tr(context, 'Experts', 'ماہرین'),
      Routes.map: tr(context, 'Shop map', 'دکانوں کا نقشہ'),
    };

    return SettingsUrduTheme(
      child: Scaffold(
        appBar: AppBar(
          title: Text(tr(context, 'Voice commands', 'آواز کے احکامات')),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            FilledButton.icon(
              onPressed: busy
                  ? null
                  : listening
                  ? onStop
                  : onStart,
              icon: Icon(listening ? Icons.stop : Icons.mic),
              label: Text(
                listening
                    ? tr(context, 'Stop listening', 'سننا بند کریں')
                    : tr(context, 'Use microphone', 'مائیک استعمال کریں'),
              ),
            ),
            const SizedBox(height: 12),
            Text(message),
            if (words.isNotEmpty)
              ListTile(
                title: Text(
                  tr(context, 'Recognised words', 'پہچانے گئے الفاظ'),
                ),
                subtitle: Text(words),
              ),
            if (!listening && !busy)
              Wrap(
                spacing: 8,
                children: [
                  for (final choice in labels.entries)
                    OutlinedButton(
                      onPressed: () => onOpen(choice.key),
                      child: Text(choice.value),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
