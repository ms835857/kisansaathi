import 'package:flutter/material.dart';

import '../../core/farm_ui.dart';
import '../../core/language.dart';
import '../settings/settings_urdu_theme.dart';
import 'store_checkout_screen.dart';
import 'store_product.dart';

class StoreCartScreen extends StatefulWidget {
  const StoreCartScreen({super.key, required this.cart});

  final Map<StoreProduct, int> cart;

  @override
  State<StoreCartScreen> createState() => _StoreCartScreenState();
}

class _StoreCartScreenState extends State<StoreCartScreen> {
  void _checkout() => Navigator.of(context).push<void>(
    MaterialPageRoute(builder: (_) => StoreCheckoutScreen(cart: widget.cart)),
  );

  @override
  Widget build(BuildContext context) {
    final cart = widget.cart;
    return SettingsUrduTheme(
      child: Scaffold(
        appBar: AppBar(title: Text(tr(context, 'Cart', 'خریداری کی ٹوکری'))),
        body: FarmList(
          children: [
            if (cart.isEmpty)
              ListTile(
                title: Text(
                  tr(context, 'Your cart is empty.', 'آپ کی ٹوکری خالی ہے۔'),
                ),
              ),
            for (final line in cart.entries)
              ListTile(
                title: Text(storeProductName(context, line.key)),
                subtitle: Text(
                  storePrice(context, line.key.price * line.value),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: tr(context, 'Remove one', 'ایک کم کریں'),
                      onPressed: () => setState(() {
                        if (line.value == 1) {
                          cart.remove(line.key);
                        } else {
                          cart[line.key] = line.value - 1;
                        }
                      }),
                      icon: const Icon(Icons.remove),
                    ),
                    Text('${line.value}'),
                    IconButton(
                      tooltip: tr(context, 'Add one', 'ایک بڑھائیں'),
                      onPressed: () =>
                          setState(() => cart[line.key] = line.value + 1),
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ),
            FilledButton(
              onPressed: cart.isEmpty ? null : _checkout,
              child: Text(
                tr(context, 'Continue to retailer', 'فروخت کنندہ کے پاس جائیں'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
