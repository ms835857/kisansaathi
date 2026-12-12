import 'package:flutter/material.dart';

import '../../core/language.dart';
import 'weather_api.dart';
import 'weather_rules.dart';

class CurrentWeatherCard extends StatelessWidget {
  final WeatherForecast forecast;

  const CurrentWeatherCard({super.key, required this.forecast});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr(context, 'Current weather', 'موجودہ موسم'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  '${forecast.currentTempC.toStringAsFixed(1)} °C',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ],
            ),
            Text(
              '${tr(context, 'Wind', 'ہوا')}: '
              '${forecast.currentWindKmh.toStringAsFixed(1)} km/h',
            ),
          ],
        ),
      ),
    );
  }
}

class WeatherAdviceList extends StatelessWidget {
  final List<WeatherAdvice> advices;

  const WeatherAdviceList({super.key, required this.advices});

  @override
  Widget build(BuildContext context) {
    if (advices.isEmpty) {
      return Card(
        color: Colors.green.shade50,
        child: ListTile(
          leading: const Icon(Icons.check_circle, color: Colors.green),
          title: Text(
            tr(
              context,
              'Good weather for farming',
              'کھیتی باڑی کے لیے موسم مناسب ہے',
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        for (final advice in advices)
          Card(
            color: Colors.orange.shade50,
            child: ListTile(
              leading: const Icon(Icons.warning_amber, color: Colors.orange),
              title: Text(tr(context, advice.titleEn, advice.titleUr)),
              subtitle: Text(tr(context, advice.messageEn, advice.messageUr)),
            ),
          ),
      ],
    );
  }
}

class ForecastDayList extends StatelessWidget {
  final List<DailyWeather> days;

  const ForecastDayList({super.key, required this.days});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr(context, '7-day forecast', '7 دن کی پیشگوئی'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        for (final day in days)
          Card(
            child: ListTile(
              title: Text(day.date),
              subtitle: Text(
                '${tr(context, 'Rain', 'بارش')}: ${day.rainChance}%  •  '
                '${tr(context, 'Wind', 'ہوا')}: ${day.maxWindKmh.toStringAsFixed(0)} km/h',
              ),
              trailing: Text(
                '${day.minTempC.toStringAsFixed(0)}° / '
                '${day.maxTempC.toStringAsFixed(0)}°C',
              ),
            ),
          ),
      ],
    );
  }
}
