import 'package:flutter/material.dart';

import '../../core/language.dart';
import 'expense_config.dart';

class ProfitSummaryCard extends StatelessWidget {
  final double totalExpense;
  final double revenue;
  final double profit;

  const ProfitSummaryCard({
    super.key,
    required this.totalExpense,
    required this.revenue,
    required this.profit,
  });

  @override
  Widget build(BuildContext context) {
    final isProfit = profit >= 0;
    return Card(
      color: isProfit ? Colors.green.shade50 : Colors.red.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${tr(context, 'Total expense', 'کل اخراجات')}: PKR ${totalExpense.toStringAsFixed(0)}',
            ),
            Text(
              '${tr(context, 'Harvest revenue', 'فصل کی آمدنی')}: PKR ${revenue.toStringAsFixed(0)}',
            ),
            const SizedBox(height: 6),
            Text(
              '${isProfit ? tr(context, 'Profit', 'منافع') : tr(context, 'Loss', 'نقصان')}: '
              'PKR ${profit.abs().toStringAsFixed(0)}',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: isProfit ? Colors.green.shade800 : Colors.red.shade800,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ExpenseListSection extends StatelessWidget {
  final List<({dynamic key, Map<String, dynamic> data})> entries;
  final void Function(dynamic key) onDelete;

  const ExpenseListSection({
    super.key,
    required this.entries,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr(context, 'Saved expenses', 'محفوظ شدہ اخراجات'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        for (final entry in entries)
          Card(
            child: ListTile(
              title: Text(
                '${tr(
                  context,
                  expenseCategories[entry.data['category']]?.en ?? 'Other',
                  expenseCategories[entry.data['category']]?.ur ?? 'دیگر',
                )} — PKR ${((entry.data['amount'] as num?) ?? 0).toStringAsFixed(0)}',
              ),
              subtitle: Text(
                '${entry.data['field'] ?? ''} • ${entry.data['date'] ?? ''}'
                '${(entry.data['note'] as String?)?.isNotEmpty == true ? ' • ${entry.data['note']}' : ''}',
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => onDelete(entry.key),
              ),
            ),
          ),
      ],
    );
  }
}
