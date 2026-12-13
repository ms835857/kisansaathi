import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../core/farm_ui.dart';
import '../../core/language.dart';
import '../../core/routes.dart';
import 'mandi_config.dart';

Future<void> initMandi() async {}

final Map<String, WidgetBuilder> mandiRoutes = {
  Routes.mandi: (context) {
    final argument = ModalRoute.of(context)?.settings.arguments;
    return MandiScreen(cropId: argument is String ? argument : null);
  },
};

class MandiScreen extends StatefulWidget {
  const MandiScreen({super.key, this.cropId});
  final String? cropId;

  @override
  State<MandiScreen> createState() => _MandiScreenState();
}

class _MandiScreenState extends State<MandiScreen> {
  late int _crop = mandiCrops.contains(widget.cropId)
      ? mandiCrops.indexOf(widget.cropId!)
      : 0;
  int _city = 0;
  int _days = 7;

  @override
  Widget build(BuildContext context) {
    final crops = [
      tr(context, 'Wheat', 'گندم'),
      tr(context, 'Tomato', 'ٹماٹر'),
      tr(context, 'Potato', 'آلو'),
      tr(context, 'Maize', 'مکئی'),
    ];
    final cities = [
      tr(context, 'Lahore', 'لاہور'),
      tr(context, 'Islamabad', 'اسلام آباد'),
      tr(context, 'Multan', 'ملتان'),
    ];
    final price = mandiSamplePrices[_crop] + mandiCityOffsets[_city];
    final values = [
      if (_days == 30)
        for (var i = 0; i < 23; i++) price - 510 + i * 5 + (i % 3) * 38,
      for (final change in mandiSampleChanges) price + change,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'Mandi rates', 'منڈی کے نرخ'))),
      body: FarmList(
        children: [
          FarmNotice(
            tr(
              context,
              'Sample data, not live rates',
              'نمونہ نرخ، موجودہ منڈی کے نرخ نہیں',
            ),
            warning: true,
          ),
          _filter(
            tr(context, 'Crop', 'فصل'),
            crops,
            _crop,
            (value) => setState(() => _crop = value),
          ),
          _filter(
            tr(context, 'City', 'شہر'),
            cities,
            _city,
            (value) => setState(() => _city = value),
          ),
          FarmNotice(
            tr(context, 'Latest sample price', 'تازہ نمونہ نرخ'),
            detail: tr(
              context,
              'Rs $price / 40 kg · Up Rs 80',
              '$price روپے / ۴۰ کلو · ۸۰ روپے زیادہ',
            ),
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
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FarmHeading(tr(context, 'Price trend', 'قیمت کا رجحان')),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 166,
                    child: LineChart(
                      LineChartData(
                        borderData: FlBorderData(show: false),
                        titlesData: const FlTitlesData(
                          topTitles: AxisTitles(),
                          rightTitles: AxisTitles(),
                          bottomTitles: AxisTitles(),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 46,
                            ),
                          ),
                        ),
                        lineBarsData: [
                          LineChartBarData(
                            spots: [
                              for (var i = 0; i < values.length; i++)
                                FlSpot(i.toDouble(), values[i].toDouble()),
                            ],
                            color: forest,
                            barWidth: 3,
                            dotData: FlDotData(show: _days == 7),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Text(
                    tr(
                      context,
                      'PKR per 40 kg · last $_days days',
                      'روپے فی ۴۰ کلو · گزشتہ $_days دن',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filter(
    String label,
    List<String> options,
    int selected,
    ValueChanged<int> onChange,
  ) => DropdownButtonFormField<int>(
    initialValue: selected,
    decoration: InputDecoration(labelText: label),
    items: [
      for (var i = 0; i < options.length; i++)
        DropdownMenuItem(value: i, child: Text(options[i])),
    ],
    onChanged: (value) {
      if (value != null) onChange(value);
    },
  );
}
