import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import '../../core/routes.dart';
import 'login_screen.dart';

Future<void> initAuth() async {
  await Hive.openBox<String>('profile');
}

final Map<String, WidgetBuilder> authRoutes = {
  Routes.login: (_) => const LoginScreen(),
};
