import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../core/language.dart';
import 'expense_calc.dart';
import 'expense_config.dart';

class ExpenseChartsSection extends StatelessWidget {
  final List<Map<String, dynamic>> expenses;

  const ExpenseChartsSection({super.key, required this.expenses});

  @override
  Widget build(BuildContext context) {
    final byCategory = groupExpensesByCategory(expenses);
    final byMonth = groupExpensesByMonth(expenses);

    // Guard against empty lists so fl_chart never tries to render zero sections/bars.
    if (byCategory.isEmpty || byMonth.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            tr(
              context,
              'Add expenses to see category and monthly charts.',
              'زمرہ وار اور ماہانہ چارٹ دیکھنے کے لیے اخراجات شامل کریں۔',
            ),
          ),
        ),
      );
    }

    final months = byMonth.keys.toList();
    final maxMonthVal = byMonth.values.reduce((a, b) => a > b ? a : b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr(context, 'Expenses by category', 'زمرے کے لحاظ سے اخراجات'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 180,
          child: PieChart(
            PieChartData(
              centerSpaceRadius: 32,
              sections: [
                for (final entry in byCategory.entries)
                  PieChartSectionData(
                    value: entry.value,
                    color: expenseCategories[entry.key]?.color ?? Colors.grey,
                    title: entry.value.toStringAsFixed(0),
                    radius: 52,
                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ),
        ),
        Wrap(
          spacing: 12,
          runSpacing: 6,
          children: [
            for (final key in byCategory.keys)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    color: expenseCategories[key]?.color ?? Colors.grey,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    tr(
                      context,
                      expenseCategories[key]?.en ?? key,
                      expenseCategories[key]?.ur ?? key,
                    ),
                  ),
                ],
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          tr(context, 'Expenses by month', 'ماہانہ اخراجات'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 200,
          child: BarChart(
            BarChartData(
              maxY: maxMonthVal * 1.2,
              borderData: FlBorderData(show: true),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      final idx = value.toInt();
                      if (idx < 0 || idx >= months.length) {
                        return const SizedBox.shrink();
                      }
                      return SideTitleWidget(
                        meta: meta,
                        child: Text(months[idx], style: const TextStyle(fontSize: 10)),
                      );
                    },
                  ),
                ),
              ),
              barGroups: [
                for (var i = 0; i < months.length; i++)
                  BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: byMonth[months[i]]!,
                        color: Colors.green.shade700,
                        width: 20,
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
