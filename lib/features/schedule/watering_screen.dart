import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import '../../core/farm_ui.dart';
import '../../core/language.dart';
import 'task_notifications.dart';
import 'watering_config.dart';

class WateringScreen extends StatefulWidget {
  const WateringScreen({super.key});

  @override
  State<WateringScreen> createState() => _WateringScreenState();
}

class _WateringScreenState extends State<WateringScreen> {
  Box<String> get _box => Hive.box<String>('watering_timer');
  int _minutes = wateringDefaultMinutes;
  int _secondsLeft = 0;
  DateTime? _endsAt;
  Timer? _ticker;
  bool _finished = false;
  bool _busy = false;

  int _remaining(DateTime end) {
    final seconds =
        (end.difference(DateTime.now()).inMilliseconds + 999) ~/ 1000;
    return seconds > 0 ? seconds : 0;
  }

  @override
  void initState() {
    super.initState();
    _minutes =
        int.tryParse(_box.get('minutes') ?? '') ?? wateringDefaultMinutes;
    final saved = DateTime.tryParse(_box.get('end') ?? '');
    if (saved == null) return;
    _secondsLeft = _remaining(saved);
    if (_secondsLeft == 0) {
      _finished = true;
    } else {
      _endsAt = saved;
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    }
  }

  void _message(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    }
  }

  Future<void> _start(String startError, String notificationWarning) async {
    setState(() => _busy = true);
    final end = DateTime.now().add(Duration(minutes: _minutes));
    try {
      // Replacing a finished timer removes its old pending reminder.
      await taskNotifications.cancelWateringEnd();
      await _box.put('end', end.toIso8601String());
      await _box.put('minutes', _minutes.toString());
      if (!mounted) return;
      setState(() {
        _endsAt = end;
        _secondsLeft = _remaining(end);
        _finished = false;
      });
      _ticker?.cancel();
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
      try {
        if (!await taskNotifications.scheduleWateringEnd(end)) {
          _message(notificationWarning);
        }
      } catch (_) {
        _message(notificationWarning);
      }
    } catch (_) {
      _message(startError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _tick() {
    final end = _endsAt;
    if (end == null) return;
    final left = _remaining(end);
    if (left == 0) _ticker?.cancel();
    setState(() {
      _secondsLeft = left;
      if (left == 0) {
        _endsAt = null;
        _finished = true;
      }
    });
  }

  Future<void> _stop(String error) async {
    setState(() => _busy = true);
    try {
      await taskNotifications.cancelWateringEnd();
      await _box.delete('end');
      _ticker?.cancel();
      if (!mounted) return;
      setState(() {
        _endsAt = null;
        _secondsLeft = 0;
        _finished = false;
      });
    } catch (_) {
      _message(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final running = _endsAt != null;
    final countdown =
        '${(_secondsLeft ~/ 60).toString().padLeft(2, '0')}'
        ':${(_secondsLeft % 60).toString().padLeft(2, '0')}';
    final startError = tr(
      context,
      'Could not start the timer. Try again.',
      'ٹائمر شروع نہیں ہو سکا۔ دوبارہ کوشش کریں۔',
    );
    final notificationWarning = tr(
      context,
      'Timer is running, but its '
          'notification could not be scheduled. Check notification permission.',
      'ٹائمر چل رہا ہے، مگر اطلاع مقرر نہیں ہو سکی۔ اطلاعات کی اجازت دیکھیں۔',
    );
    final stopError = tr(
      context,
      'Could not cancel the reminder. Try again.',
      'یاد دہانی منسوخ نہیں ہوئی۔ دوبارہ کوشش کریں۔',
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(tr(context, 'Watering timer', 'آبپاشی کا ٹائمر')),
      ),
      body: FarmList(
        children: [
          FarmNotice(
            tr(context, 'Simulated motor', 'موٹر کا نمونہ'),
            detail: tr(
              context,
              'The timer can remind you when time is up.',
              'وقت پورا ہونے پر ٹائمر یاد دلا سکتا ہے۔',
            ),
            warning: true,
          ),
          Card(
            color: leaf,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Column(
                children: [
                  Text(
                    running || _finished ? countdown : '$_minutes:00',
                    style: Theme.of(context).textTheme.displayMedium,
                  ),
                  Text(
                    running
                        ? tr(context, 'Running', 'چل رہا ہے')
                        : _finished
                        ? tr(context, 'Finished', 'مکمل ہوا')
                        : tr(context, 'Minutes selected', 'منتخب منٹ'),
                  ),
                ],
              ),
            ),
          ),
          if (!running)
            Wrap(
              spacing: 8,
              children: [
                for (final minutes in wateringMinuteOptions)
                  ChoiceChip(
                    label: Text(tr(context, '$minutes min', '$minutes منٹ')),
                    selected: minutes == _minutes,
                    onSelected: _busy
                        ? null
                        : (_) => setState(() => _minutes = minutes),
                  ),
              ],
            ),
          ElevatedButton(
            onPressed: _busy
                ? null
                : running
                ? () => _stop(stopError)
                : () => _start(startError, notificationWarning),
            child: Text(
              running
                  ? tr(context, 'Stop', 'روکیں')
                  : tr(context, 'Start timer', 'ٹائمر شروع کریں'),
            ),
          ),
        ],
      ),
    );
  }
}
