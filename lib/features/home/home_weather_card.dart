import 'package:flutter/material.dart';

import '../../core/contracts.dart';
import '../../core/farm_ui.dart';
import '../../core/language.dart';

class HomeWeatherCard extends StatelessWidget {
  const HomeWeatherCard({
    super.key,
    required this.forecast,
    required this.onTap,
  });
  final Future<WeatherSummary?> forecast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FutureBuilder<WeatherSummary?>(
    future: forecast,
    builder: (context, snapshot) {
      final weather = snapshot.data;
      return Card(
        color: forest,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr(context, 'Weather today', 'آج کا موسم'),
                        style: const TextStyle(color: leaf),
                      ),
                      if (snapshot.connectionState == ConnectionState.waiting)
                        const LinearProgressIndicator(color: lime)
                      else if (weather == null)
                        Text(
                          tr(
                            context,
                            'Weather unavailable',
                            'موسم دستیاب نہیں',
                          ),
                          style: const TextStyle(color: cream),
                        )
                      else ...[
                        Text(
                          '${weather.tempC.round()}°C',
                          style: const TextStyle(
                            color: cream,
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${tr(context, 'Rain chance', 'بارش کا امکان')} · ${weather.rainChance}%',
                          style: const TextStyle(color: lime),
                        ),
                      ],
                    ],
                  ),
                ),
                const Icon(Icons.cloud, color: lime, size: 40),
              ],
            ),
          ),
        ),
      );
    },
  );
}
