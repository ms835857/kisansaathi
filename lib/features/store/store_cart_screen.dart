import 'package:flutter/material.dart';

import '../../core/language.dart';
import '../settings/settings_urdu_theme.dart';
import 'store_checkout_screen.dart';
import 'store_history_screen.dart';
import 'store_product.dart';

class StoreCartScreen extends StatefulWidget {
  const StoreCartScreen({super.key, required this.cart});

  final Map<StoreProduct, int> cart;

  @override
  State<StoreCartScreen> createState() => _StoreCartScreenState();
}

class _StoreCartScreenState extends State<StoreCartScreen> {
  void _checkout() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => StoreCheckoutScreen(cart: widget.cart)),
    );
    if (saved != true || !mounted) return;
    widget.cart.clear();
    Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute(builder: (_) => const StoreHistoryScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = widget.cart;
    return SettingsUrduTheme(
      child: Scaffold(
        appBar: AppBar(title: Text(tr(context, 'Cart', 'خریداری کی ٹوکری'))),
        body: ListView(
          padding: const EdgeInsets.all(16),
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
            ListTile(
              title: Text(tr(context, 'Demo total', 'نمونہ کل رقم')),
              trailing: Text(storePrice(context, storeCartTotal(cart))),
            ),
            FilledButton(
              onPressed: cart.isEmpty ? null : _checkout,
              child: Text(tr(context, 'Checkout', 'آرڈر مکمل کریں')),
            ),
          ],
        ),
      ),
    );
  }
}
