import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/farm_ui.dart';
import '../../core/language.dart';
import '../../core/routes.dart';
import 'mandi_config.dart';
import 'mandi_chart.dart';
import 'mandi_rates.dart';

Future<void> initMandi() async {}

final Map<String, WidgetBuilder> mandiRoutes = {
  Routes.mandi: (context) {
    final argument = ModalRoute.settingsOf(context)?.arguments;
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
  late String _crop = mandiCrops.containsKey(widget.cropId)
      ? widget.cropId!
      : '';
  String _city = mandiCities.first;
  late Future<MandiReport> _rates = loadMandiRates(_city, _crop);

  void _refresh({String? city, String? crop}) => setState(() {
    _city = city ?? _city;
    _crop = crop ?? _crop;
    _rates = loadMandiRates(_city, _crop);
  });

  @override
  Widget build(BuildContext context) {
    final crops = {
      '': tr(context, 'All commodities', 'تمام اجناس'),
      'wheat': tr(context, 'Wheat', 'گندم'),
      'tomato': tr(context, 'Tomato', 'ٹماٹر'),
      'potato': tr(context, 'Potato', 'آلو'),
      'corn': tr(context, 'Maize', 'مکئی'),
    };
    final cities = {
      'rawalpindi': tr(context, 'Rawalpindi', 'راولپنڈی'),
      'lahore': tr(context, 'Lahore', 'لاہور'),
      'multan': tr(context, 'Multan', 'ملتان'),
      'faisalabad': tr(context, 'Faisalabad', 'فیصل آباد'),
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(tr(context, 'Mandi rates', 'منڈی کے نرخ')),
        actions: [
          IconButton(
            tooltip: tr(context, 'Refresh', 'تازہ کریں'),
            onPressed: () => _refresh(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<MandiReport>(
        future: _rates,
        builder: (context, snapshot) {
          final report = snapshot.data;
          final matches = report?.rates;
          return FarmList(
            children: [
              DropdownButtonFormField<String>(
                initialValue: _city,
                decoration: InputDecoration(
                  labelText: tr(context, 'Market', 'منڈی'),
                ),
                items: [
                  for (final city in cities.entries)
                    DropdownMenuItem(value: city.key, child: Text(city.value)),
                ],
                onChanged: (city) {
                  if (city != null) _refresh(city: city);
                },
              ),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  for (final crop in crops.entries)
                    ChoiceChip(
                      label: Text(crop.value),
                      selected: _crop == crop.key,
                      onSelected: (_) => _refresh(crop: crop.key),
                    ),
                ],
              ),
              if (snapshot.connectionState == ConnectionState.waiting)
                const Center(child: CircularProgressIndicator())
              else if (snapshot.hasError)
                FarmNotice(
                  tr(
                    context,
                    'Could not load market rates.',
                    'منڈی کے نرخ لوڈ نہیں ہو سکے۔',
                  ),
                  warning: true,
                )
              else if (matches == null || matches.isEmpty)
                FarmNotice(
                  tr(
                    context,
                    'No published rates for this selection.',
                    'اس انتخاب کے لیے کوئی شائع شدہ نرخ دستیاب نہیں۔',
                  ),
                )
              else
                for (final rate in matches)
                  Card(
                    child: ListTile(
                      title: Text(rate.commodity),
                      subtitle: Text(
                        rate.stale
                            ? tr(
                                context,
                                '${rate.date} · Older report',
                                '${rate.date} · پرانی رپورٹ',
                              )
                            : rate.date,
                      ),
                      trailing: Text('${rate.price} ${rate.unit}'),
                    ),
                  ),
              if (snapshot.connectionState == ConnectionState.done &&
                  report != null &&
                  report.history.length > 1)
                MandiChart(
                  key: ValueKey('$_city/$_crop'),
                  history: report.history,
                  unit: report.rates.firstOrNull?.unit,
                ),
              TextButton(
                onPressed: () => launchUrl(
                  mandiSourceUrl(_city, _crop),
                  mode: LaunchMode.externalApplication,
                ),
                child: Text(
                  tr(
                    context,
                    'AMIS Punjab via MandiOye',
                    'منڈی اوئے کے ذریعے اے ایم آئی ایس پنجاب',
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
