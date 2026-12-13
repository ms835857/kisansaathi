import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/farm_ui.dart';
import '../../core/language.dart';
import '../../core/routes.dart';
import '../settings/settings_urdu_theme.dart';
import 'store_product.dart';

class StoreProductScreen extends StatefulWidget {
  const StoreProductScreen({
    super.key,
    required this.product,
    required this.onAdd,
  });

  final StoreProduct product;
  final VoidCallback onAdd;

  @override
  State<StoreProductScreen> createState() => _StoreProductScreenState();
}

class _StoreProductScreenState extends State<StoreProductScreen> {
  late final _shops = _loadShops();

  Future<List<Map<String, Object?>>> _loadShops() async {
    final json = await rootBundle.loadString('assets/shops/shops.json');
    final shops = List<Map<String, Object?>>.from(jsonDecode(json) as List);
    // Shop IDs connect the demo catalogue to the same addresses shown on the map.
    return shops
        .where((shop) => widget.product.shopIds.contains(shop['id']))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final added = tr(
      context,
      'Added to the cart.',
      'خریداری کی ٹوکری میں شامل ہو گیا۔',
    );
    return SettingsUrduTheme(
      child: Scaffold(
        appBar: AppBar(title: Text(storeProductName(context, product))),
        body: FarmList(
          children: [
            const SampleNotice(),
            const Card(
              color: leaf,
              child: Padding(
                padding: EdgeInsets.all(30),
                child: Icon(Icons.local_florist, color: forest, size: 58),
              ),
            ),
            ListTile(
              title: Text(storeCategory(context, product.category)),
              subtitle: Text(tr(context, 'Demo price', 'نمونہ قیمت')),
              trailing: Text(storePrice(context, product.price)),
            ),
            FilledButton(
              onPressed: () {
                widget.onAdd();
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(content: Text(added)));
              },
              child: Text(tr(context, 'Add to cart', 'ٹوکری میں شامل کریں')),
            ),
            ListTile(
              title: Text(
                tr(
                  context,
                  'Available at (demo)',
                  'نمونے کے لیے دستیاب دکانیں',
                ),
              ),
            ),
            FutureBuilder(
              future: _shops,
              builder: (context, snapshot) {
                if (snapshot.hasError || snapshot.data?.isEmpty == true) {
                  return ListTile(
                    title: Text(
                      tr(
                        context,
                        'No shops to display.',
                        'دکھانے کے لیے کوئی دکان نہیں۔',
                      ),
                    ),
                  );
                }
                final shops = snapshot.data;
                if (shops == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                return Column(
                  children: [
                    for (final shop in shops)
                      ListTile(
                        title: Text(
                          tr(
                            context,
                            shop['nameEn'] as String,
                            shop['nameUr'] as String,
                          ),
                        ),
                        trailing: const Icon(Icons.map_outlined),
                        onTap: () => Navigator.pushNamed(
                          context,
                          Routes.map,
                          arguments: shop['id'],
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
