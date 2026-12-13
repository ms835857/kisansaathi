import 'package:flutter/material.dart';

import '../../core/farm_ui.dart';
import '../../core/language.dart';
import '../settings/settings_urdu_theme.dart';
import 'store_cart_screen.dart';
import 'store_config.dart';
import 'store_history_screen.dart';
import 'store_product.dart';
import 'store_product_screen.dart';

// Keep the cart across Store visits until checkout completes or the app closes.
final _cart = <StoreProduct, int>{};

class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  // Reuse the loaded catalogue while the filters or language change.
  late final _products = loadStoreProducts();
  late final _search = TextEditingController(text: widget.initialQuery);
  String _category = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open(Widget screen) {
    Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) => SettingsUrduTheme(
    child: Scaffold(
      appBar: AppBar(
        title: Text(tr(context, 'Store', 'دکان')),
        actions: [
          IconButton(
            tooltip: tr(context, 'Order history', 'پچھلے آرڈر'),
            onPressed: () => _open(const StoreHistoryScreen()),
            icon: const Icon(Icons.receipt_long),
          ),
          IconButton(
            tooltip: tr(context, 'Cart', 'خریداری کی ٹوکری'),
            onPressed: () => _open(StoreCartScreen(cart: _cart)),
            icon: const Icon(Icons.shopping_cart_outlined),
          ),
        ],
      ),
      bottomNavigationBar: const FarmNavigation(3),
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
          final query = _search.text.trim().toLowerCase();
          final matches = products.where((product) {
            return (_category.isEmpty || product.category == _category) &&
                product.matches(query);
          });
          return FarmList(
            children: [
              FarmNotice(
                tr(context, 'Demo store', 'آزمائشی دکان'),
                detail: tr(
                  context,
                  'Prices and orders are simulated.',
                  'قیمتیں اور آرڈر نمونے کے لیے ہیں۔',
                ),
                warning: true,
              ),
              TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  labelText: tr(
                    context,
                    'Search products',
                    'مصنوعات تلاش کریں',
                  ),
                ),
              ),
              Wrap(
                spacing: 7,
                runSpacing: 5,
                children: [
                  for (final category in ['', ...storeCategories])
                    ChoiceChip(
                      label: Text(storeCategory(context, category)),
                      selected: _category == category,
                      onSelected: (_) => setState(() => _category = category),
                    ),
                ],
              ),
              if (matches.isEmpty)
                FarmHeading(
                  tr(
                    context,
                    'No matching products.',
                    'کوئی مماثل مصنوعات نہیں ملیں۔',
                  ),
                ),
              for (final product in matches)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.storefront),
                    title: Text(storeProductName(context, product)),
                    subtitle: Text(storeCategory(context, product.category)),
                    trailing: Text(storePrice(context, product.price)),
                    onTap: () => _open(
                      StoreProductScreen(
                        product: product,
                        onAdd: () => _cart.update(
                          product,
                          (quantity) => quantity + 1,
                          ifAbsent: () => 1,
                        ),
                      ),
                    ),
                  ),
                ),
              FilledButton(
                onPressed: () => _open(StoreCartScreen(cart: _cart)),
                child: Text(tr(context, 'View cart', 'ٹوکری دیکھیں')),
              ),
              OutlinedButton(
                onPressed: () => _open(const StoreHistoryScreen()),
                child: Text(tr(context, 'Order history', 'پچھلے آرڈر')),
              ),
            ],
          );
        },
      ),
    ),
  );
}
