import 'package:flutter/material.dart';

import '../../core/contracts.dart';
import '../../core/routes.dart';
import '../../core/services.dart';
import 'store_screen.dart';

Future<void> initStore() async {
  Services.shop = _StoreNavigator();
}

class _StoreNavigator implements ShopNavigator {
  @override
  void openStore(BuildContext context, {String? query}) {
    Navigator.pushNamed(context, Routes.store, arguments: query);
  }

  @override
  void openExperts(BuildContext context, {String? cropId}) {
    Navigator.pushNamed(context, Routes.experts, arguments: cropId);
  }
}

final Map<String, WidgetBuilder> storeRoutes = {
  Routes.store: (context) {
    final query = ModalRoute.settingsOf(context)?.arguments;
    return StoreScreen(initialQuery: query is String ? query : '');
  },
};
