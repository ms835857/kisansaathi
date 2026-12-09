import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/language.dart';

class WateringScreen extends StatefulWidget {
  const WateringScreen({super.key});

  @override
  State<WateringScreen> createState() => _WateringScreenState();
}

class _WateringScreenState extends State<WateringScreen> {
  int _minutes = 5;
  int _secondsLeft = 0;
  DateTime? _endsAt;
  Timer? _ticker;
  bool _finished = false;

  void _start() {
    _ticker?.cancel();
    setState(() {
      _endsAt = DateTime.now().add(Duration(minutes: _minutes));
      _secondsLeft = _minutes * 60;
      _finished = false;
    });
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final end = _endsAt;
    if (end == null) return;
    // Compare with the end time so a paused app does not lose elapsed time.
    final left = (end.difference(DateTime.now()).inMilliseconds + 999) ~/ 1000;
    if (left <= 0) _ticker?.cancel();
    setState(() {
      _secondsLeft = left > 0 ? left : 0;
      if (left <= 0) {
        _endsAt = null;
        _finished = true;
      }
    });
  }

  void _stop() {
    _ticker?.cancel();
    setState(() {
      _endsAt = null;
      _secondsLeft = 0;
      _finished = false;
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final running = _endsAt != null;
    final countdown = '${(_secondsLeft ~/ 60).toString().padLeft(2, '0')}'
        ':${(_secondsLeft % 60).toString().padLeft(2, '0')}';
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'Watering timer', 'آبپاشی کا ٹائمر'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(tr(context, 'Motor is simulated; this timer does not control '
            'equipment.', 'موٹر فرضی ہے؛ یہ ٹائمر کسی آلے کو کنٹرول نہیں کرتا۔')),
        const SizedBox(height: 16),
        DropdownButtonFormField<int>(
          initialValue: _minutes,
          decoration: InputDecoration(labelText: tr(context, 'Minutes', 'منٹ')),
          items: [1, 5, 10, 15, 30, 60].map((minutes) => DropdownMenuItem(
            value: minutes, child: Text('$minutes'),
          )).toList(),
          onChanged: running ? null : (value) {
            if (value != null) setState(() => _minutes = value);
          },
        ),
        const SizedBox(height: 16),
        Text(countdown, style: Theme.of(context).textTheme.displayMedium),
        Text(running ? tr(context, 'Running', 'چل رہا ہے')
            : _finished ? tr(context, 'Finished', 'مکمل ہوا')
            : tr(context, 'Ready', 'تیار')),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: running ? _stop : _start,
          child: Text(running ? tr(context, 'Stop', 'روکیں')
              : tr(context, 'Start', 'شروع کریں')),
        ),
      ]),
    );
  }
}
