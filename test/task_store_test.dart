import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:kisansaathi/features/schedule/task_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory testData;
  final canceledIds = <int>[];
  const channel = MethodChannel('dexterous.com/flutter/local_notifications');

  setUpAll(() async {
    testData = await Directory.systemTemp.createTemp('kisansaathi-tasks-');
    Hive.init(testData.path);
    await Hive.openBox<Map>('tasks');
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'cancel') {
        canceledIds.add((call.arguments as Map)['id'] as int);
      }
      return null;
    });
  });

  tearDownAll(() async {
    await Hive.close();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    await testData.delete(recursive: true);
  });

  test('crop offset creates one persistent task for each field', () async {
    final box = Hive.box<Map>('tasks');
    await taskStore.ensureForField(
        'field-1', 'North plot', 'wheat', DateTime(2026, 11, 1));
    await taskStore.ensureForField(
        'field-1', 'North plot', 'wheat', DateTime(2026, 11, 1));
    expect(box.length, 1); // Reopening a field must not duplicate reminders.

    final task = taskStore.all().single;
    expect(task['date'], '2026-11-22T00:00:00.000');
    expect(task['done'], false);
    expect(taskStore.onDay(DateTime(2026, 11, 22)), hasLength(1));
    expect(taskStore.isOverdue(task, DateTime(2026, 11, 23)), true);
    expect(taskStore.isOverdue(task, DateTime(2026, 11, 22)), false);

    await taskStore.markDone(task['id'] as int);
    expect(canceledIds, contains((task['id'] as int) + 1));
    expect(taskStore.isOverdue(taskStore.all().single,
        DateTime(2026, 11, 23)), false);
    canceledIds.clear();
    await taskStore.removeField('field-1');
    expect(box, isEmpty);
    expect(canceledIds, contains((task['id'] as int) + 1));
  });
}
