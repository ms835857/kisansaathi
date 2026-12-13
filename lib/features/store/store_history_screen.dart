import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import '../../core/farm_ui.dart';
import '../../core/language.dart';
import '../settings/settings_urdu_theme.dart';
import 'store_config.dart';
import 'store_product.dart';

class StoreHistoryScreen extends StatefulWidget {
  const StoreHistoryScreen({super.key});

  @override
  State<StoreHistoryScreen> createState() => _StoreHistoryScreenState();
}

class _StoreHistoryScreenState extends State<StoreHistoryScreen> {
  late final Box<Map> _orders = Hive.box<Map>(storeOrdersBox);
  late final Timer _clock;

  @override
  void initState() {
    super.initState();
    // Refresh the simulated status only while the history screen is open.
    _clock = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _clock.cancel();
    super.dispose();
  }

  String _status(BuildContext context, int createdAt) {
    final age = DateTime.now().difference(
      DateTime.fromMillisecondsSinceEpoch(createdAt),
    );
    if (age >= storeDeliveredAfter) {
      return tr(context, 'Delivered', 'پہنچا دیا گیا');
    }
    if (age >= storePackedAfter) return tr(context, 'Packed', 'پیک ہو گیا');
    return tr(context, 'Placed', 'درج ہو گیا');
  }

  @override
  Widget build(BuildContext context) => SettingsUrduTheme(
    child: Scaffold(
      appBar: AppBar(title: Text(tr(context, 'Order history', 'پچھلے آرڈر'))),
      body: ValueListenableBuilder(
        valueListenable: _orders.listenable(),
        builder: (context, orders, _) {
          if (orders.isEmpty) {
            return Center(
              child: Text(
                tr(
                  context,
                  'No demo orders yet.',
                  'ابھی کوئی نمونہ آرڈر نہیں ہے۔',
                ),
              ),
            );
          }
          return FarmList(
            children: [
              FarmNotice(
                tr(context, 'Demo orders', 'نمونہ آرڈر'),
                detail: tr(
                  context,
                  'Order statuses are simulated.',
                  'آرڈر کی حالت نمونے کے لیے دکھائی گئی ہے۔',
                ),
                warning: true,
              ),
              for (final key in orders.keys.toList().reversed)
                _orderTile(context, key as int, orders.get(key)!),
            ],
          );
        },
      ),
    ),
  );

  Widget _orderTile(BuildContext context, int key, Map order) {
    final lines = order['lines'] as List;
    return ExpansionTile(
      title: Text(
        tr(context, 'Demo order #${key + 1}', 'نمونہ آرڈر نمبر ${key + 1}'),
      ),
      subtitle: Text(_status(context, order['createdAt'] as int)),
      trailing: Text(storePrice(context, order['total'] as int)),
      children: [
        for (final line in lines)
          ListTile(
            title: Text(
              tr(context, line['nameEn'] as String, line['nameUr'] as String),
            ),
            subtitle: Text(
              tr(
                context,
                'Quantity: ${line['quantity']}',
                'تعداد: ${line['quantity']}',
              ),
            ),
          ),
        ListTile(
          title: Text(
            tr(context, 'Cash on delivery', 'سامان ملنے پر نقد ادائیگی'),
          ),
        ),
      ],
    );
  }
}
