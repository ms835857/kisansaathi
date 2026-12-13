import 'package:flutter/material.dart';

import '../../core/farm_ui.dart';
import '../../core/language.dart';
import '../settings/settings_urdu_theme.dart';
import 'store_cart_screen.dart';
import 'store_config.dart';
import 'store_checkout_screen.dart';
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
            onPressed: () =>
                openRetailer(context, Uri.https(storeHost, storeOrdersPath)),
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
          final catalog = snapshot.data;
          if (catalog == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final query = _search.text.trim().toLowerCase();
          final matches = catalog.products.where((product) {
            return (_category.isEmpty || product.category == _category) &&
                product.matches(query);
          });
          return FarmList(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/store/category-photos.png',
                  fit: BoxFit.cover,
                ),
              ),
              FarmNotice(
                tr(context, 'Seed Beej catalogue', 'سیڈ بیج کی مصنوعات'),
                detail: catalog.live
                    ? tr(
                        context,
                        'Confirm price and shipping with the retailer.',
                        'قیمت اور ترسیل کی تصدیق فروخت کنندہ سے کریں۔',
                      )
                    : tr(
                        context,
                        'Saved catalogue. Check current prices and stock at Seed Beej.',
                        'محفوظ فہرست۔ تازہ قیمت اور دستیابی سیڈ بیج سے معلوم کریں۔',
                      ),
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
                    leading: StoreProductPhoto(product: product, size: 48),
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
            ],
          );
        },
      ),
    ),
  );
}
