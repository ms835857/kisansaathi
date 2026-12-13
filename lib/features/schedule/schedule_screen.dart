import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../core/farm_ui.dart';
import '../../core/language.dart';
import '../../core/routes.dart';
import 'task_notifications.dart';
import 'task_store.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  DateTime _selected = DateTime.now();
  DateTime _focused = DateTime.now();

  Future<void> _testNotification(
    String sentText,
    String deniedText,
    String errorText,
  ) async {
    try {
      final allowed = await taskNotifications.testInTenSeconds();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(allowed ? sentText : deniedText)));
      if (allowed) await taskStore.rescheduleFuture();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorText)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tasks = taskStore.onDay(_selected);
    final today = DateTime.now();
    final sentText = tr(
      context,
      'Test reminder requested for about 10 seconds from now.',
      'آزمائشی اطلاع تقریباً 10 سیکنڈ بعد کے لیے مقرر ہوئی۔',
    );
    final deniedText = tr(
      context,
      'Allow notifications in Android settings.',
      'اینڈرائیڈ کی ترتیبات میں اطلاعات کی اجازت دیں۔',
    );
    final errorText = tr(
      context,
      'Could not schedule the test reminder.',
      'آزمائشی اطلاع مقرر نہیں ہو سکی۔',
    );
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'Schedule', 'شیڈول'))),
      body: FarmList(
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: TableCalendar<Map>(
                rowHeight: 42,
                calendarStyle: const CalendarStyle(
                  todayDecoration: BoxDecoration(
                    color: leaf,
                    shape: BoxShape.circle,
                  ),
                  todayTextStyle: TextStyle(color: forest),
                  selectedDecoration: BoxDecoration(
                    color: forest,
                    shape: BoxShape.circle,
                  ),
                ),
                firstDay: DateTime(today.year - 5),
                lastDay: DateTime(today.year + 5),
                focusedDay: _focused,
                locale: Localizations.localeOf(context).languageCode,
                headerStyle: const HeaderStyle(formatButtonVisible: false),
                selectedDayPredicate: (day) => isSameDay(day, _selected),
                eventLoader: taskStore.onDay,
                onDaySelected: (selected, focused) => setState(() {
                  _selected = selected;
                  _focused = focused;
                }),
                onPageChanged: (focused) => _focused = focused,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              tr(context, 'Tasks on selected day', 'منتخب دن کے کام'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          if (tasks.isEmpty)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                tr(context, 'No tasks on this day', 'اس دن کوئی کام نہیں'),
              ),
            ),
          for (final task in tasks)
            Card(
              child: ListTile(
                leading: const Icon(Icons.event_available),
                title: Text(
                  tr(context, task['en'] as String, task['ur'] as String),
                ),
                subtitle: Text(
                  '${task['fieldName']} • '
                  '${taskStore.isOverdue(task, today)
                      ? tr(context, 'Overdue', 'تاخیر شدہ')
                      : task['done'] == true
                      ? tr(context, 'Done', 'مکمل')
                      : tr(context, 'Pending', 'باقی')}',
                ),
                trailing: task['done'] == true
                    ? const Icon(Icons.check_circle)
                    : const Icon(Icons.radio_button_unchecked),
                onTap: task['done'] == true
                    ? null
                    : () async {
                        await taskStore.markDone(task['id'] as int);
                        if (mounted) setState(() {});
                      },
              ),
            ),
          FilledButton.tonal(
            onPressed: () => Navigator.pushNamed(context, Routes.watering),
            child: Text(tr(context, 'Watering timer', 'آبپاشی کا ٹائمر')),
          ),
          OutlinedButton(
            onPressed: () => _testNotification(sentText, deniedText, errorText),
            child: Text(
              tr(
                context,
                'Test notification in 10 seconds',
                '10 سیکنڈ میں آزمائشی اطلاع',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
