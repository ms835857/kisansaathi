import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kisansaathi/features/schedule/task_notifications.dart';
import 'package:kisansaathi/features/schedule/watering_config.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('dexterous.com/flutter/local_notifications');
  final calls = <MethodCall>[];
  var permissionGranted = true;

  setUpAll(() async {
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      if (call.method == 'initialize') return true;
      if (call.method == 'requestNotificationsPermission') {
        return permissionGranted;
      }
      return null;
    });
    await taskNotifications.init();
  });

  tearDownAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('watering reminder uses Karachi and cancels its own ID', () async {
    calls.clear();
    final end = DateTime.now().add(const Duration(minutes: 5));
    expect(await taskNotifications.scheduleWateringEnd(end), true);
    final scheduled = calls.singleWhere((call) => call.method == 'zonedSchedule');
    final data = scheduled.arguments as Map;
    expect(data['id'], wateringNotificationId);
    expect(data['timeZoneName'], 'Asia/Karachi');
    expect((data['platformSpecifics'] as Map)['scheduleMode'],
        'inexactAllowWhileIdle');

    await taskNotifications.cancelWateringEnd();
    final canceled = calls.singleWhere((call) => call.method == 'cancel');
    expect((canceled.arguments as Map)['id'], wateringNotificationId);
  });

  test('denied notification permission does not schedule an alarm', () async {
    calls.clear();
    permissionGranted = false;
    final end = DateTime.now().add(const Duration(minutes: 5));
    expect(await taskNotifications.scheduleWateringEnd(end), false);
    expect(calls.where((call) => call.method == 'zonedSchedule'), isEmpty);
    permissionGranted = true;
  });
}
