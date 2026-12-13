import 'package:flutter/material.dart';

import '../../core/farm_ui.dart';
import '../../core/language.dart';
import '../../core/routes.dart';
import '../offline/offline_module.dart';
import 'weather_config.dart';

Future<void> initWeather() async {}

final Map<String, WidgetBuilder> weatherRoutes = {
  Routes.weather: (_) => const WeatherScreen(),
};

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});
  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  bool _showSample = true;

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.dateOnly(DateTime.now());
    final locale = MaterialLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'Weather', 'موسم'))),
      body: FarmList(
        children: [
          const OfflineBanner(),
          if (_showSample) ...[
            const SampleNotice(),
            FarmNotice(
              tr(context, 'Islamabad', 'اسلام آباد'),
              detail: tr(
                context,
                'Sample forecast for the default location.',
                'طے شدہ مقام کے لیے نمونہ پیش گوئی۔',
              ),
            ),
            Card(
              color: forest,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr(
                              context,
                              'Current temperature',
                              'موجودہ درجہ حرارت',
                            ),
                            style: const TextStyle(color: leaf),
                          ),
                          Text(
                            '${sampleHighs.first}°C',
                            style: const TextStyle(
                              color: cream,
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            tr(
                              context,
                              'Rain likely tomorrow · 70%',
                              'کل بارش کا امکان · ۷۰٪',
                            ),
                            style: const TextStyle(color: lime),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.cloud, size: 42, color: lime),
                  ],
                ),
              ),
            ),
            FarmNotice(
              tr(context, 'Rain tomorrow', 'کل بارش کا امکان'),
              detail: tr(
                context,
                'Consider delaying irrigation today.',
                'آج آبپاشی مؤخر کرنے پر غور کریں۔',
              ),
            ),
            FarmHeading(tr(context, '7-day forecast', '۷ روزہ پیش گوئی')),
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < sampleHighs.length; i++)
                    ListTile(
                      leading: Icon(
                        sampleRain[i] > 60
                            ? Icons.cloud
                            : Icons.wb_sunny_outlined,
                      ),
                      title: Text(
                        locale.formatMediumDate(today.add(Duration(days: i))),
                      ),
                      subtitle: Text(
                        '${tr(context, 'Rain', 'بارش')} · ${sampleRain[i]}%',
                      ),
                      trailing: Text('${sampleHighs[i]}° / ${sampleLows[i]}°'),
                    ),
                ],
              ),
            ),
          ] else
            FarmNotice(
              tr(context, 'Weather unavailable', 'موسم دستیاب نہیں'),
              detail: tr(
                context,
                'Turn on demo mode to view the sample forecast.',
                'نمونہ پیش گوئی دیکھنے کے لیے آزمائشی موڈ چالو کریں۔',
              ),
              warning: true,
            ),
          Card(
            child: SwitchListTile(
              title: Text(tr(context, 'Demo mode', 'آزمائشی موڈ')),
              value: _showSample,
              onChanged: (value) => setState(() => _showSample = value),
            ),
          ),
        ],
      ),
    );
  }
}
