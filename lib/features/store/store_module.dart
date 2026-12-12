import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/language.dart';
import '../../core/routes.dart';

Future<void> initStore() async {}

final Map<String, WidgetBuilder> storeRoutes = {
  Routes.store: (_) => const StoreScreen(),
};

class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key});

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  // Keep the bundled catalogue available as the language changes.
  late final _products = _loadProducts();

  Future<List<Map<String, Object?>>> _loadProducts() async {
    final json = await rootBundle.loadString('assets/store/products.json');
    return List<Map<String, Object?>>.from(jsonDecode(json) as List);
  }

  @override
  Widget build(BuildContext context) {
    final categories = {
      'seed': tr(context, 'Seeds', 'بیج'),
      'fertilizer': tr(context, 'Fertilizer', 'کھاد'),
      'medicine': tr(context, 'Plant medicine', 'پودوں کی دوا'),
      'tool': tr(context, 'Tools', 'اوزار'),
    };

    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'Store', 'دکان'))),
      body: FutureBuilder(
        future: _products,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                tr(
                  context,
                  'Could not load the catalogue.',
                  'مصنوعات کی فہرست لوڈ نہیں ہو سکی۔',
                ),
              ),
            );
          }
          final products = snapshot.data;
          if (products == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              ListTile(
                title: Text(
                  tr(
                    context,
                    'Demo products and prices',
                    'نمونہ مصنوعات اور قیمتیں',
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    final price = product['price'] as int;
                    return ListTile(
                      title: Text(
                        tr(
                          context,
                          product['nameEn'] as String,
                          product['nameUr'] as String,
                        ),
                      ),
                      subtitle: Text(categories[product['category']]!),
                      trailing: Text(tr(context, 'PKR $price', '$price روپے')),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
