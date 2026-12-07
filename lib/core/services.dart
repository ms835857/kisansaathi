import 'package:flutter/material.dart';

import 'contracts.dart';
import 'language.dart';
import 'routes.dart';

class Services {
  static WeatherService weather = FakeWeatherService();
  static FieldService fields = FakeFieldService();
  static NotificationService notifications = FakeNotificationService();
  static ShopNavigator shop = FakeShopNavigator();
}

class FakeWeatherService implements WeatherService {
  @override
  Future<WeatherSummary?> today() async =>
      const WeatherSummary(25, 40, 'Sample weather', 'نمونہ موسم');
}

class FakeFieldService implements FieldService {
  @override
  List<FieldCrop> all() => [
    FieldCrop('sample-1', 'Sample field', 'tomato', DateTime(2026, 12, 1)),
  ];
}

class FakeNotificationService implements NotificationService {
  @override
  Future<void> showNow(int id, String title, String body) async {
    debugPrint('Sample notification $id: $title — $body');
  }
}

class FakeShopNavigator implements ShopNavigator {
  @override
  void openStore(BuildContext context, {String? query}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Builder(builder: (context) =>
          Text(tr(context, 'Sample store navigation', 'نمونہ دکان کی رہنمائی')))),
    );
    Navigator.pushNamed(context, Routes.store, arguments: query);
  }

  @override
  void openExperts(BuildContext context, {String? cropId}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Builder(builder: (context) =>
          Text(tr(context, 'Sample expert navigation', 'نمونہ ماہرین کی رہنمائی')))),
    );
    Navigator.pushNamed(context, Routes.experts, arguments: cropId);
  }
}
