import 'package:flutter/material.dart';

import '../../core/placeholder_screen.dart';
import '../../core/routes.dart';

Future<void> initExpense() async {}

final Map<String, WidgetBuilder> expenseRoutes = {
  Routes.expenses: (_) => const PlaceholderScreen('Expenses', 'اخراجات'),
};
