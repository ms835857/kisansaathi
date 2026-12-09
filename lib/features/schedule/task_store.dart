import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import 'task_notifications.dart';

class TaskStore {
  Box<Map> get _box => Hive.box<Map>('tasks');

  late final Future<Map<String, dynamic>> _crops = _loadCrops();

  Future<Map<String, dynamic>> _loadCrops() async {
    final text = await rootBundle.loadString('assets/schedule/crops.json');
    final crops = jsonDecode(text) as List<dynamic>;
    return {for (final crop in crops) crop['id'] as String: crop};
  }

  List<Map> all() {
    final tasks = [
      for (final key in _box.keys)
        if (_box.get(key) case final Map data)
          {...data, 'id': key},
    ];
    tasks.sort((a, b) => (a['date'] as String).compareTo(b['date'] as String));
    return tasks;
  }

  List<Map> onDay(DateTime day) => [
    for (final task in all())
      if (DateUtils.isSameDay(DateTime.parse(task['date'] as String), day)) task,
  ];

  bool isOverdue(Map task, DateTime today) {
    final date = DateTime.parse(task['date'] as String);
    final startToday = DateTime(today.year, today.month, today.day);
    return task['done'] != true && date.isBefore(startToday);
  }

  Future<void> ensureForField(String fieldId, String fieldName,
      String cropId, DateTime sowingDate) async {
    if (all().any((task) => task['fieldId'] == fieldId)) return;
    final crop = (await _crops)[cropId] as Map<String, dynamic>?;
    if (crop == null) return;
    for (final template in crop['tasks'] as List<dynamic>) {
      final day = template['day'] as int;
      // Dates are derived from sowing, not entered separately by the user.
      final date = sowingDate.add(Duration(days: day));
      final task = <String, dynamic>{
        'fieldId': fieldId,
        'fieldName': fieldName,
        'cropId': cropId,
        'type': template['type'],
        'day': day,
        'date': date.toIso8601String(),
        'en': template['en'],
        'ur': template['ur'],
        'done': false,
      };
      final key = await _box.add(task);
      if (key < 9998) await _schedule(key + 1, task);
    }
  }

  Future<void> _schedule(int id, Map task) async {
    try {
      await taskNotifications.scheduleTask(id, task);
    } catch (error) {
      debugPrint('Could not schedule task $id: $error');
    }
  }

  Future<void> rescheduleFuture() async {
    for (final task in all()) {
      if (task['done'] != true && (task['id'] as int) < 9998) {
        await _schedule((task['id'] as int) + 1, task);
      }
    }
  }

  Future<void> markDone(int id) async {
    final task = _box.get(id);
    if (task == null) return;
    await _box.put(id, {...task, 'done': true});
    await taskNotifications.cancel(id + 1);
  }

  Future<void> removeField(String fieldId) async {
    for (final task in all().where((task) => task['fieldId'] == fieldId)) {
      final id = task['id'] as int;
      await taskNotifications.cancel(id + 1);
      await _box.delete(id);
    }
  }
}

final taskStore = TaskStore();
