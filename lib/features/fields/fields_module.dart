import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import '../../core/services.dart';
import '../../core/placeholder_screen.dart';
import '../../core/routes.dart';
import 'field_store.dart';
import 'fields_screen.dart';

Future<void> initFields() async {
  await Hive.openBox<Map>('fields');
  Services.fields = fieldStore;
}

final Map<String, WidgetBuilder> fieldsRoutes = {
  Routes.fields: (_) => const FieldsScreen(),
  Routes.cropGuide: (_) => const PlaceholderScreen('Crop guide', 'فصل کی رہنمائی'),
};
