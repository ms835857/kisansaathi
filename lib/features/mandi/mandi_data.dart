import 'dart:convert';

import 'package:flutter/services.dart';

import 'mandi_config.dart';

class MandiRate {
  final String crop;
  final String city;
  final double price;
  final String date;

  const MandiRate({
    required this.crop,
    required this.city,
    required this.price,
    required this.date,
  });

  factory MandiRate.fromJson(Map<String, dynamic> json) => MandiRate(
    crop: json['crop'] as String,
    city: json['city'] as String,
    price: (json['price'] as num).toDouble(),
    date: json['date'] as String,
  );
}

Future<List<MandiRate>> loadMandiRates() async {
  final raw = await rootBundle.loadString(mandiRatesAssetPath);
  final list = jsonDecode(raw) as List<dynamic>;
  return list
      .map((item) => MandiRate.fromJson(item as Map<String, dynamic>))
      .toList();
}

List<MandiRate> filterMandiRates(
  List<MandiRate> all,
  String crop,
  String city,
  int days,
) {
  final filtered = all
      .where((r) => r.crop == crop && r.city == city)
      .toList()
    ..sort((a, b) => a.date.compareTo(b.date));

  if (filtered.length <= days) return filtered;
  return filtered.sublist(filtered.length - days);
}
