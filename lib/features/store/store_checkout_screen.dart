import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/farm_ui.dart';
import '../../core/language.dart';
import 'store_config.dart';
import 'store_product.dart';

Future<void> openRetailer(BuildContext context, Uri url) async {
  if (url.scheme != 'https' || url.host != storeHost) return;
  try {
    if (await launchUrl(url, mode: LaunchMode.externalApplication)) return;
  } on PlatformException {
    // The shopper can retry if the browser did not open.
  }
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          tr(
            context,
            'Could not open Seed Beej.',
            'سیڈ بیج نہیں کھل سکا۔',
            listen: false,
          ),
        ),
      ),
    );
  }
}

class StoreCheckoutScreen extends StatelessWidget {
  const StoreCheckoutScreen({super.key, required this.cart});
  final Map<StoreProduct, int> cart;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(tr(context, 'Retailer checkout', 'فروخت کنندہ کا چیک آؤٹ')),
    ),
    body: FarmList(
      children: [
        FarmNotice(
          tr(context, 'Buy through Seed Beej', 'سیڈ بیج سے خریدیں'),
          detail: tr(
            context,
            'Open each item once to add it to the retailer’s browser cart. Then review stock, shipping and payment in that cart.',
            'ہر چیز ایک بار کھول کر فروخت کنندہ کی براؤزر ٹوکری میں شامل کریں۔ پھر وہاں دستیابی، ترسیل اور ادائیگی دیکھیں۔',
          ),
        ),
        for (final line in cart.entries)
          ListTile(
            title: Text(storeProductName(context, line.key)),
            subtitle: Text(
              tr(context, 'Quantity ${line.value}', 'تعداد ${line.value}'),
            ),
            trailing: const Icon(Icons.open_in_new),
            onTap: () =>
                openRetailer(context, line.key.retailerLink(line.value)),
          ),
        FilledButton.icon(
          onPressed: () =>
              openRetailer(context, Uri.https(storeHost, storeCartPath)),
          icon: const Icon(Icons.shopping_cart_checkout),
          label: Text(
            tr(context, 'Open Seed Beej cart', 'سیڈ بیج کی ٹوکری کھولیں'),
          ),
        ),
      ],
    ),
  );
}
