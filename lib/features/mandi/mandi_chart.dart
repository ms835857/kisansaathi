import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../core/farm_ui.dart';
import '../../core/language.dart';
import 'mandi_rates.dart';

class MandiChart extends StatefulWidget {
  const MandiChart({super.key, required this.history, required this.unit});
  final List<MandiHistory> history;
  final String? unit;

  @override
  State<MandiChart> createState() => _MandiChartState();
}

class _MandiChartState extends State<MandiChart> {
  int _days = 7;

  @override
  Widget build(BuildContext context) {
    final end = widget.history.last.date;
    final start = end.subtract(Duration(days: _days - 1));
    final points = [
      for (final entry in widget.history)
        if (!entry.date.isBefore(start))
          FlSpot(entry.date.difference(start).inDays.toDouble(), entry.price),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FarmHeading(
              tr(context, 'Published price trend', 'شائع شدہ قیمت کا رجحان'),
            ),
            Wrap(
              spacing: 8,
              children: [
                for (final days in [7, 30])
                  ChoiceChip(
                    label: Text(tr(context, '$days days', '$days دن')),
                    selected: _days == days,
                    onSelected: (_) => setState(() => _days = days),
                  ),
              ],
            ),
            if (points.length > 1)
              SizedBox(
                height: 160,
                child: LineChart(
                  LineChartData(
                    minX: 0,
                    maxX: (_days - 1).toDouble(),
                    titlesData: const FlTitlesData(
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 48,
                        ),
                      ),
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        spots: points,
                        color: forest,
                        barWidth: 3,
                      ),
                    ],
                  ),
                ),
              )
            else
              Text(
                tr(
                  context,
                  'Only one rate published in this period.',
                  'اس مدت میں صرف ایک نرخ شائع ہوا۔',
                ),
              ),
            if (widget.unit case final unit?) Text(unit),
          ],
        ),
      ),
    );
  }
}
