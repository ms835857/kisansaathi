import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

class TaskNotifications {
  final _plugin = FlutterLocalNotificationsPlugin();
  late final tz.Location _karachi;
  bool _allowed = false;

  static const _details = NotificationDetails(android: AndroidNotificationDetails(
    'crop_tasks', 'Crop tasks',
    channelDescription: 'Field care reminders',
    importance: Importance.high,
  ));

  Future<void> init() async {
    tzdata.initializeTimeZones();
    _karachi = tz.getLocation('Asia/Karachi');
    tz.setLocalLocation(_karachi);
    await _plugin.initialize(settings: const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    ));
    await requestPermission();
  }

  Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    _allowed = await android?.requestNotificationsPermission() ?? true;
    return _allowed;
  }

  Future<void> scheduleTask(int id, Map task) async {
    if (!_allowed) return;
    final date = DateTime.parse(task['date'] as String);
    final when = tz.TZDateTime(_karachi, date.year, date.month, date.day, 9);
    if (!when.isAfter(tz.TZDateTime.now(_karachi))) return;
    await _plugin.zonedSchedule(
      id: id,
      title: 'KisanSaathi / کسان ساتھی',
      body: '${task['en']} / ${task['ur']}',
      scheduledDate: when,
      notificationDetails: _details,
      // Inexact avoids asking for the exact-alarm permission.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<bool> testInTenSeconds() async {
    if (!await requestPermission()) return false;
    await _plugin.zonedSchedule(
      id: 9999,
      title: 'KisanSaathi / کسان ساتھی',
      body: 'Test notification / آزمائشی اطلاع',
      scheduledDate: tz.TZDateTime.now(_karachi).add(
        const Duration(seconds: 10)),
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
    return true;
  }

  Future<void> cancel(int id) => _plugin.cancel(id: id);
}

final taskNotifications = TaskNotifications();
