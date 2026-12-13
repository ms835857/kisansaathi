import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import '../../core/contracts.dart';
import '../../core/farm_ui.dart';
import '../../core/language.dart';
import '../../core/routes.dart';
import '../../core/services.dart';
import 'expense_charts.dart';
import 'expense_form.dart';

Future<void> initExpense() async {
  await Hive.openBox<Map>('expenses');
}

final Map<String, WidgetBuilder> expenseRoutes = {
  Routes.expenses: (_) => const ExpenseScreen(),
};

class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key});
  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  Future<void> _openForm(bool income) async {
    final fields = income ? const <FieldCrop>[] : Services.fields.all();
    final entry = await Navigator.push<Map>(
      context,
      MaterialPageRoute(
        builder: (_) => ExpenseForm(fields: fields, income: income),
      ),
    );
    if (entry != null) {
      await (await Hive.openBox<Map>('expenses')).add(entry);
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final box = Hive.isBoxOpen('expenses') ? Hive.box<Map>('expenses') : null;
    final rows = box?.toMap() ?? <dynamic, Map>{};
    final expenses = rows.entries
        .where((row) => row.value['type'] == 'expense')
        .toList();
    double sum(Iterable<Map> rows) =>
        rows.fold<double>(0, (n, row) => n + (row['amount'] as num));
    final spent = sum(expenses.map((row) => row.value));
    final received = sum(rows.values.where((row) => row['type'] == 'income'));
    final net = received - spent;
    String money(double amount) => tr(
      context,
      'Rs ${amount.toStringAsFixed(2)}',
      '${amount.toStringAsFixed(2)} روپے',
    );
    final labels = expenseCategories(context);
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'Expenses', 'اخراجات'))),
      body: FarmList(
        children: [
          Row(
            children: [
              Expanded(
                child: FarmNotice(
                  tr(context, 'Total expenses', 'کل خرچ'),
                  detail: money(spent),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FarmNotice(
                  tr(context, 'Harvest income', 'فصل کی آمدنی'),
                  detail: money(received),
                ),
              ),
            ],
          ),
          FarmNotice(
            net < 0
                ? tr(context, 'Net loss', 'خالص نقصان')
                : tr(context, 'Net profit', 'خالص منافع'),
            detail: money(net.abs()),
            warning: net < 0,
          ),
          FilledButton.icon(
            onPressed: () => _openForm(false),
            icon: const Icon(Icons.add),
            label: Text(tr(context, 'Add expense', 'خرچ درج کریں')),
          ),
          OutlinedButton(
            onPressed: () => _openForm(true),
            child: Text(tr(context, 'Add income', 'آمدنی درج کریں')),
          ),
          if (expenses.isEmpty)
            FarmHeading(
              tr(context, 'No expenses yet', 'ابھی کوئی خرچ درج نہیں'),
              detail: tr(
                context,
                'Record a farm expense to see it here.',
                'کھیت کا خرچ درج کریں، وہ یہاں دکھائی دے گا۔',
              ),
            )
          else ...[
            ExpenseCharts(expenses: expenses.map((row) => row.value).toList()),
            FarmHeading(tr(context, 'Recent expenses', 'تازہ اخراجات')),
            for (final row in expenses.reversed)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.receipt_long),
                  title: Text(labels[row.value['category'] as int]),
                  subtitle: Text(
                    '${row.value['field']} · ${money((row.value['amount'] as num).toDouble())}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: tr(context, 'Delete expense', 'خرچ حذف کریں'),
                    onPressed: () async {
                      await box?.delete(row.key);
                      if (mounted) setState(() {});
                    },
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
