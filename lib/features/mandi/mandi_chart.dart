import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../core/language.dart';
import 'mandi_data.dart';

class MandiPriceChart extends StatelessWidget {
  final List<MandiRate> rates;

  const MandiPriceChart({super.key, required this.rates});

  @override
  Widget build(BuildContext context) {
    if (rates.isEmpty) {
      return Center(
        child: Text(tr(context, 'No rate data available', 'نرخ کا ڈیٹا دستیاب نہیں')),
      );
    }

    final spots = <FlSpot>[
      for (var i = 0; i < rates.length; i++) FlSpot(i.toDouble(), rates[i].price),
    ];

    final prices = rates.map((r) => r.price);
    final minPrice = prices.reduce((a, b) => a < b ? a : b);
    final maxPrice = prices.reduce((a, b) => a > b ? a : b);
    // Add padding so a flat line still renders cleanly without zero Y range.
    final minY = (minPrice - 100).clamp(0, double.infinity).toDouble();
    final maxY = maxPrice + 100;
    final step = rates.length > 10 ? 7.0 : 2.0;

    return SizedBox(
      height: 240,
      child: LineChart(
        LineChartData(
          minY: minY,
          maxY: maxY,
          gridData: const FlGridData(show: true),
          borderData: FlBorderData(show: true),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 48,
                getTitlesWidget: (value, meta) => SideTitleWidget(
                  meta: meta,
                  child: Text(
                    value.toInt().toString(),
                    style: const TextStyle(fontSize: 10),
                  ),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: step,
                reservedSize: 28,
                getTitlesWidget: (value, meta) {
                  final idx = value.toInt();
                  if (idx < 0 || idx >= rates.length) {
                    return const SizedBox.shrink();
                  }
                  // Show MM-DD so labels stay short on narrow phone screens.
                  final shortDate = rates[idx].date.substring(5);
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(shortDate, style: const TextStyle(fontSize: 10)),
                  );
                },
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: Colors.green.shade700,
              barWidth: 3,
              dotData: FlDotData(show: rates.length <= 10),
            ),
          ],
        ),
      ),
    );
  }
}
