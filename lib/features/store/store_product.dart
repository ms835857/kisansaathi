import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../../core/language.dart';
import 'store_config.dart';

class StoreProduct {
  const StoreProduct({
    required this.id,
    required this.nameEn,
    required this.nameUr,
    required this.category,
    required this.price,
    required this.photo,
    required this.url,
    required this.simple,
  });

  factory StoreProduct.fromJson(Map<String, dynamic> json, [Map? live]) {
    final prices = live?['prices'] as Map?;
    final amount = int.tryParse(prices?['price'] as String? ?? '');
    final minorUnit = prices?['currency_minor_unit'] as int? ?? 0;
    var divisor = 1;
    for (var i = 0; i < minorUnit; i++) {
      divisor *= 10;
    }
    final images = live?['images'] as List?;
    return StoreProduct(
      id: json['id'] as int,
      nameEn: json['nameEn'] as String,
      nameUr: json['nameUr'] as String,
      category: json['category'] as String,
      price: amount == null ? json['price'] as num : amount / divisor,
      photo: images?.firstOrNull?['src'] as String? ?? json['photo'] as String,
      url: live?['permalink'] as String? ?? json['url'] as String,
      simple: live == null
          ? json['simple'] as bool
          : live['type'] == 'simple' && live['sold_individually'] != true,
    );
  }

  final int id;
  final String nameEn, nameUr, category, photo, url;
  final num price;
  final bool simple;

  @override
  bool operator ==(Object other) => other is StoreProduct && id == other.id;

  @override
  int get hashCode => id.hashCode;

  bool matches(String query) => [
    nameEn,
    nameUr,
    category,
  ].any((value) => value.toLowerCase().contains(query));

  Uri retailerLink(int quantity) => simple
      ? Uri.https(storeHost, storeCartPath, {
          'add-to-cart': '$id',
          'quantity': '$quantity',
        })
      : Uri.parse(url);
}

typedef StoreCatalog = ({List<StoreProduct> products, bool live});

Future<StoreCatalog> loadStoreProducts() async {
  final json = await rootBundle.loadString('assets/store/products.json');
  final rows = List<Map<String, dynamic>>.from(jsonDecode(json) as List);
  try {
    final url = Uri.https(storeHost, storeCatalogPath, {
      'include': rows.map((row) => row['id']).join(','),
      'per_page': '${rows.length}',
    });
    final response = await http.get(url).timeout(storeRequestTimeout);
    if (response.statusCode == 200) {
      final products = jsonDecode(response.body) as List;
      final byId = {for (final product in products) product['id']: product};
      if (byId.isNotEmpty) {
        return (
          products: [
            for (final row in rows)
              if (byId[row['id']] case final Map product)
                if (product['is_in_stock'] == true &&
                    product['is_purchasable'] == true)
                  StoreProduct.fromJson(row, product),
          ],
          live: true,
        );
      }
    }
  } catch (_) {
    // Keep the last sourced catalogue when the shop feed is unavailable.
  }
  return (products: rows.map(StoreProduct.fromJson).toList(), live: false);
}

String storeProductName(BuildContext context, StoreProduct product) =>
    tr(context, product.nameEn, product.nameUr);

String storeCategory(BuildContext context, String category) =>
    switch (category) {
      'seed' => tr(context, 'Seeds', 'بیج'),
      'fertilizer' => tr(context, 'Soil and fertilizer', 'مٹی اور کھاد'),
      'medicine' => tr(context, 'Plant care', 'پودوں کی دیکھ بھال'),
      'tool' => tr(context, 'Tools and supplies', 'اوزار اور سامان'),
      'plant' => tr(context, 'Plants', 'پودے'),
      _ => tr(context, 'All categories', 'تمام اقسام'),
    };

String storePrice(BuildContext context, num amount) {
  final price = amount == amount.round()
      ? '${amount.round()}'
      : amount.toStringAsFixed(2);
  return tr(context, 'PKR $price', '$price روپے');
}

class StoreProductPhoto extends StatelessWidget {
  const StoreProductPhoto({
    super.key,
    required this.product,
    required this.size,
  });
  final StoreProduct product;
  final double size;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(8),
    child: Image.network(
      product.photo,
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => SizedBox(
        width: size,
        height: size,
        child: const Icon(Icons.image_outlined),
      ),
    ),
  );
}
