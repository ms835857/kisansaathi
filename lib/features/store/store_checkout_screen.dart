import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import '../../core/farm_ui.dart';
import '../../core/language.dart';
import '../settings/settings_urdu_theme.dart';
import 'store_config.dart';
import 'store_product.dart';

class StoreCheckoutScreen extends StatefulWidget {
  const StoreCheckoutScreen({super.key, required this.cart});

  final Map<StoreProduct, int> cart;

  @override
  State<StoreCheckoutScreen> createState() => _StoreCheckoutScreenState();
}

class _StoreCheckoutScreenState extends State<StoreCheckoutScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _placeOrder(String failure) async {
    if (_saving || widget.cart.isEmpty || !_form.currentState!.validate()) {
      return;
    }
    setState(() => _saving = true);
    try {
      final orders = Hive.box<Map>(storeOrdersBox);
      // Save the price and quantity from checkout so old receipts stay accurate.
      await orders.add({
        'name': _name.text.trim(),
        'phone': _phone.text.trim(),
        'address': _address.text.trim(),
        'createdAt': DateTime.now().millisecondsSinceEpoch,
        'total': storeCartTotal(widget.cart),
        'lines': [
          for (final line in widget.cart.entries)
            line.key.orderLine(line.value),
        ],
      });
    } on Exception {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(failure)));
      return;
    }
    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final requiredField = tr(
      context,
      'This field is required.',
      'یہ خانہ ضروری ہے۔',
    );
    final invalidPhone = tr(
      context,
      'Enter a valid phone number.',
      'درست فون نمبر درج کریں۔',
    );
    final failure = tr(
      context,
      'Could not save the order.',
      'آرڈر محفوظ نہیں ہو سکا۔',
    );

    String? requiredText(String? value) =>
        value == null || value.trim().isEmpty ? requiredField : null;

    return SettingsUrduTheme(
      child: Scaffold(
        appBar: AppBar(title: Text(tr(context, 'Checkout', 'آرڈر مکمل کریں'))),
        body: PopScope(
          canPop: !_saving,
          child: Form(
            key: _form,
            child: FarmList(
              eager: true,
              children: [
                FarmNotice(
                  tr(context, 'Demo order', 'نمونہ آرڈر'),
                  detail: tr(
                    context,
                    'No real delivery will be arranged.',
                    'حقیقی ترسیل نہیں ہوگی۔',
                  ),
                  warning: true,
                ),
                TextFormField(
                  controller: _name,
                  enabled: !_saving,
                  decoration: InputDecoration(
                    labelText: tr(context, 'Name', 'نام'),
                  ),
                  validator: requiredText,
                ),
                TextFormField(
                  controller: _phone,
                  enabled: !_saving,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: tr(context, 'Phone', 'فون'),
                  ),
                  validator: (value) {
                    final requiredError = requiredText(value);
                    if (requiredError != null) return requiredError;
                    final phone = value!.replaceAll(RegExp(r'[\s()-]'), '');
                    return RegExp(r'^\+?[0-9]{10,15}$').hasMatch(phone)
                        ? null
                        : invalidPhone;
                  },
                ),
                TextFormField(
                  controller: _address,
                  enabled: !_saving,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: tr(context, 'Address', 'پتہ'),
                  ),
                  validator: requiredText,
                ),
                ListTile(
                  title: Text(
                    tr(
                      context,
                      'Cash on delivery',
                      'سامان ملنے پر نقد ادائیگی',
                    ),
                  ),
                  trailing: Text(
                    storePrice(context, storeCartTotal(widget.cart)),
                  ),
                ),
                FilledButton(
                  onPressed: _saving ? null : () => _placeOrder(failure),
                  child: Text(
                    _saving
                        ? tr(context, 'Saving order…', 'آرڈر محفوظ ہو رہا ہے…')
                        : tr(context, 'Place demo order', 'نمونہ آرڈر دیں'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
