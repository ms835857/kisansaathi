import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import '../../core/routes.dart';
import '../../core/services.dart';
import '../fields/field_store.dart';
import 'schedule_screen.dart';
import 'task_notifications.dart';
import 'task_store.dart';
import 'watering_screen.dart';

Future<void> initSchedule() async {
  await Hive.openBox<String>('watering_timer');
  await taskNotifications.init();
  Services.notifications = taskNotifications;
  // Existing fields get tasks after an app update, without duplicating them.
  for (final field in fieldStore.all()) {
    await taskStore.ensureForField(
        field.id, field.fieldName, field.cropId, field.sowingDate);
  }
  await taskStore.rescheduleFuture();
}

final Map<String, WidgetBuilder> scheduleRoutes = {
  Routes.schedule: (_) => const ScheduleScreen(),
  Routes.watering: (_) => const WateringScreen(),
};
