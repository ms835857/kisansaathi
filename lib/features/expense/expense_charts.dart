import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../core/farm_ui.dart';
import '../../core/language.dart';
import 'expense_form.dart';

class ExpenseCharts extends StatelessWidget {
  const ExpenseCharts({super.key, required this.expenses});
  final List<Map> expenses;

  @override
  Widget build(BuildContext context) {
    final labels = expenseCategories(context);
    final categories = List.filled(labels.length, 0.0);
    final months = <DateTime, double>{};
    for (final expense in expenses) {
      final date = DateTime.parse(expense['date'] as String);
      final month = DateTime(date.year, date.month);
      final value = (expense['amount'] as num).toDouble();
      categories[expense['category'] as int] += value;
      months.update(month, (amount) => amount + value, ifAbsent: () => value);
    }
    final dates = months.keys.toList()..sort();
    final recent = dates.reversed.take(4).toList().reversed.toList();
    final active = [
      for (var i = 0; i < categories.length; i++)
        if (categories[i] > 0) i,
    ];
    const palette = [
      forest,
      Color(0xff51765c),
      ochre,
      Color(0xff759456),
      Color(0xff965b42),
      muted,
    ];
    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FarmHeading(tr(context, 'Spending by category', 'قسم وار خرچ')),
                SizedBox(
                  height: 130,
                  child: PieChart(
                    PieChartData(
                      centerSpaceRadius: 33,
                      sections: [
                        for (final i in active)
                          PieChartSectionData(
                            value: categories[i],
                            color: palette[i],
                            showTitle: false,
                            radius: 26,
                          ),
                      ],
                    ),
                  ),
                ),
                for (final i in active)
                  Text(
                    '● ${labels[i]} · ${categories[i].toStringAsFixed(2)}',
                    style: TextStyle(color: palette[i]),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FarmHeading(tr(context, 'Monthly spending', 'ماہانہ خرچ')),
                const SizedBox(height: 12),
                SizedBox(
                  height: 120,
                  child: BarChart(
                    BarChartData(
                      titlesData: const FlTitlesData(show: false),
                      borderData: FlBorderData(show: false),
                      barGroups: [
                        for (var i = 0; i < recent.length; i++)
                          BarChartGroupData(
                            x: i,
                            barRods: [
                              BarChartRodData(
                                toY: months[recent[i]]!,
                                color: forest,
                                width: 24,
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (final month in recent)
                      Expanded(
                        child: Text(
                          MaterialLocalizations.of(context)
                              .formatMonthYear(month),
                          textAlign: TextAlign.center,
                        ),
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
