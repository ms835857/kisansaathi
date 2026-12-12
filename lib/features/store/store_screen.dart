import 'package:flutter/material.dart';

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
          return ListView(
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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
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
              ),
              ListTile(
                title: Text(tr(context, 'Category', 'قسم')),
                trailing: DropdownButton<String>(
                  value: _category,
                  items: [
                    for (final category in ['', ...storeCategories])
                      DropdownMenuItem(
                        value: category,
                        child: Text(storeCategory(context, category)),
                      ),
                  ],
                  onChanged: (category) =>
                      setState(() => _category = category ?? ''),
                ),
              ),
              if (matches.isEmpty)
                ListTile(
                  title: Text(
                    tr(
                      context,
                      'No matching products.',
                      'کوئی مماثل مصنوعات نہیں ملیں۔',
                    ),
                  ),
                ),
              for (final product in matches)
                ListTile(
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
            ],
          );
        },
      ),
    ),
  );
}
