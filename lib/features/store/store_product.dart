import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/language.dart';

class StoreProduct {
  StoreProduct.fromJson(Map<String, Object?> json)
    : id = json['id'] as String,
      nameEn = json['nameEn'] as String,
      nameUr = json['nameUr'] as String,
      category = json['category'] as String,
      price = json['price'] as int,
      keywords = List<String>.from(json['keywords'] as List),
      shopIds = List<String>.from(json['shopIds'] as List);

  final String id, nameEn, nameUr, category;
  final int price;
  final List<String> keywords, shopIds;

  // A product loaded on another visit still refers to the same cart item.
  @override
  bool operator ==(Object other) => other is StoreProduct && id == other.id;

  @override
  int get hashCode => id.hashCode;

  bool matches(String query) => [
    nameEn,
    nameUr,
    ...keywords,
  ].any((value) => value.toLowerCase().contains(query));

  Map<String, Object> orderLine(int quantity) => {
    'nameEn': nameEn,
    'nameUr': nameUr,
    'price': price,
    'quantity': quantity,
  };
}

Future<List<StoreProduct>> loadStoreProducts() async {
  final json = await rootBundle.loadString('assets/store/products.json');
  final rows = List<Map<String, Object?>>.from(jsonDecode(json) as List);
  return [for (final row in rows) StoreProduct.fromJson(row)];
}

String storeProductName(BuildContext context, StoreProduct product) =>
    tr(context, product.nameEn, product.nameUr);

String storeCategory(BuildContext context, String category) =>
    switch (category) {
      'seed' => tr(context, 'Seeds', 'بیج'),
      'fertilizer' => tr(context, 'Fertilizer', 'کھاد'),
      'medicine' => tr(context, 'Plant medicine', 'پودوں کی دوا'),
      'tool' => tr(context, 'Tools', 'اوزار'),
      _ => tr(context, 'All categories', 'تمام اقسام'),
    };

String storePrice(BuildContext context, int amount) =>
    tr(context, 'PKR $amount', '$amount روپے');

int storeCartTotal(Map<StoreProduct, int> cart) =>
    cart.entries.fold(0, (total, line) => total + line.key.price * line.value);
