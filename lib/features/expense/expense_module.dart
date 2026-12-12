import 'package:flutter/material.dart';
import 'package:hive_ce/hive.dart';

import '../../core/routes.dart';
import 'expense_config.dart';
import 'expense_screen.dart';

Future<void> initExpense() async {
  await Hive.openBox(expenseBoxName);
}

final Map<String, WidgetBuilder> expenseRoutes = {
  Routes.expenses: (_) => const ExpenseScreen(),
};
