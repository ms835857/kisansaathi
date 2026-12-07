import 'package:flutter/material.dart';

class WeatherSummary {
  final double tempC;
  final int rainChance;
  final String adviceEn;
  final String adviceUr;

  const WeatherSummary(
    this.tempC,
    this.rainChance,
    this.adviceEn,
    this.adviceUr,
  );
}

class FieldCrop {
  final String id;
  final String fieldName;
  final String cropId;
  final DateTime sowingDate;

  const FieldCrop(this.id, this.fieldName, this.cropId, this.sowingDate);
}

abstract class WeatherService {
  Future<WeatherSummary?> today();
}

abstract class FieldService {
  List<FieldCrop> all();
}

abstract class NotificationService {
  Future<void> showNow(int id, String title, String body);
}

abstract class ShopNavigator {
  void openStore(BuildContext context, {String? query});

  void openExperts(BuildContext context, {String? cropId});
}
