import 'package:flutter/material.dart';
import 'package:hive_ce/hive.dart';

import '../../core/farm_ui.dart';
import '../../core/language.dart';
import '../../core/routes.dart';
import '../../core/services.dart';
import '../offline/offline_module.dart';
import 'weather_cards.dart';
import 'weather_config.dart';
import 'weather_rules.dart';
import 'weather_service.dart';

final _weather = OpenMeteoWeatherService();

Future<void> initWeather() async {
  await Hive.openBox(weatherBoxName);
  Services.weather = _weather;
}

final Map<String, WidgetBuilder> weatherRoutes = {
  Routes.weather: (_) => const WeatherScreen(),
};

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  late Future<WeatherReading?> _reading = _weather.load();

  void _refresh() => setState(() => _reading = _weather.load());

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(tr(context, 'Weather', 'موسم')),
      actions: [
        IconButton(
          tooltip: tr(context, 'Refresh', 'تازہ کریں'),
          onPressed: _refresh,
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: FutureBuilder<WeatherReading?>(
      future: _reading,
      builder: (context, snapshot) {
        final reading = snapshot.data;
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        return FarmList(
          children: [
            const OfflineBanner(),
            if (reading == null) ...[
              FarmNotice(
                tr(context, 'Weather unavailable', 'موسم دستیاب نہیں'),
                detail: tr(
                  context,
                  'Check your internet and try again.',
                  'انٹرنیٹ چیک کریں اور دوبارہ کوشش کریں۔',
                ),
                warning: true,
              ),
              OutlinedButton(
                onPressed: _refresh,
                child: Text(tr(context, 'Try again', 'دوبارہ کوشش کریں')),
              ),
            ] else ...[
              if (reading.savedAt case final savedAt?)
                FarmNotice(
                  tr(context, 'Saved forecast', 'محفوظ پیش گوئی'),
                  detail: MaterialLocalizations.of(context)
                      .formatMediumDate(savedAt.toLocal()),
                  warning: true,
                )
              else
                FarmNotice(
                  reading.currentLocation
                      ? tr(context, 'Current location', 'موجودہ مقام')
                      : tr(
                          context,
                          defaultLocationNameEn,
                          defaultLocationNameUr,
                        ),
                  detail: reading.currentLocation
                      ? null
                      : tr(
                          context,
                          'Showing Islamabad because your location is unavailable.',
                          'مقام دستیاب نہ ہونے کی وجہ سے اسلام آباد کا موسم دکھایا جا رہا ہے۔',
                        ),
                ),
              CurrentWeatherCard(forecast: reading.forecast),
              if (reading.savedAt == null)
                WeatherAdviceList(
                  advices: evaluateWeatherRules(reading.forecast),
                ),
              ForecastDayList(days: reading.forecast.days),
              Text(tr(context, 'Source: Open-Meteo', 'ماخذ: اوپن میٹیو')),
            ],
          ],
        );
      },
    ),
  );
}
