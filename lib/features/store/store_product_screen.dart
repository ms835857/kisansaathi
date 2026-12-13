import 'package:flutter/material.dart';

import '../../core/farm_ui.dart';
import '../../core/language.dart';
import '../settings/settings_urdu_theme.dart';
import 'store_checkout_screen.dart';
import 'store_product.dart';

class StoreProductScreen extends StatelessWidget {
  const StoreProductScreen({
    super.key,
    required this.product,
    required this.onAdd,
  });

  final StoreProduct product;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => SettingsUrduTheme(
    child: Scaffold(
      appBar: AppBar(title: Text(storeProductName(context, product))),
      body: FarmList(
        children: [
          Center(child: StoreProductPhoto(product: product, size: 260)),
          ListTile(
            title: Text(storeProductName(context, product)),
            subtitle: Text(storeCategory(context, product.category)),
            trailing: Text(storePrice(context, product.price)),
          ),
          FilledButton(
            onPressed: () {
              if (!product.simple) {
                openRetailer(context, Uri.parse(product.url));
                return;
              }
              onAdd();
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(
                      tr(
                        context,
                        'Added to your cart.',
                        'آپ کی ٹوکری میں شامل ہو گیا۔',
                        listen: false,
                      ),
                    ),
                  ),
                );
            },
            child: Text(
              product.simple
                  ? tr(context, 'Add to cart', 'ٹوکری میں شامل کریں')
                  : tr(
                      context,
                      'Choose options at Seed Beej',
                      'سیڈ بیج پر قسم منتخب کریں',
                    ),
            ),
          ),
          OutlinedButton(
            onPressed: () => openRetailer(context, Uri.parse(product.url)),
            child: Text(
              tr(
                context,
                'See seller’s product details',
                'فروخت کنندہ کی تفصیلات دیکھیں',
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
