import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import '../../core/contracts.dart';
import '../../core/language.dart';
import '../../core/routes.dart';
import '../../core/services.dart';
import '../offline/offline_module.dart';

Future<void> initHome() async {
  await Hive.openBox<Map>('tasks');
}

final Map<String, WidgetBuilder> homeRoutes = {
  Routes.home: (_) => const HomeScreen(),
};

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final Future<WeatherSummary?> _weather = Services.weather.today();

  List<Map> _todayTasks() {
    if (!Hive.isBoxOpen('tasks')) return [];
    final now = DateTime.now();
    return [
      for (final task in Hive.box<Map>('tasks').values)
        if (DateTime.tryParse(task['date']?.toString() ?? '') case final DateTime date)
          if (date.year == now.year && date.month == now.month &&
              date.day == now.day && task['done'] != true)
            task,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final entries = [
      (Routes.login, tr(context, 'Login', 'لاگ ان')),
      (Routes.fields, tr(context, 'Fields', 'کھیت')),
      (Routes.cropGuide, tr(context, 'Crop guide', 'فصل کی رہنمائی')),
      (Routes.schedule, tr(context, 'Schedule', 'شیڈول')),
      (Routes.watering, tr(context, 'Watering timer', 'آبپاشی کا ٹائمر')),
      (Routes.scan, tr(context, 'Disease scan', 'بیماری کی جانچ')),
      (Routes.weather, tr(context, 'Weather', 'موسم')),
      (Routes.mandi, tr(context, 'Mandi rates', 'منڈی کے نرخ')),
      (Routes.expenses, tr(context, 'Expenses', 'اخراجات')),
      (Routes.experts, tr(context, 'Experts', 'ماہرین')),
      (Routes.map, tr(context, 'Map', 'نقشہ')),
      (Routes.store, tr(context, 'Store', 'دکان')),
      (Routes.settings, tr(context, 'Settings', 'ترتیبات')),
      (Routes.voice, tr(context, 'Voice', 'آواز')),
    ];
    final tasks = _todayTasks();
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'KisanSaathi', 'کسان ساتھی'))),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          const OfflineBanner(),
          FutureBuilder<WeatherSummary?>(
            future: _weather,
            builder: (context, snapshot) {
              final weather = snapshot.data;
              return Card(child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tr(context, 'Weather today', 'آج کا موسم'),
                        style: Theme.of(context).textTheme.titleMedium),
                    if (Services.weather is FakeWeatherService)
                      Text(tr(context, 'Sample data', 'نمونہ ڈیٹا')),
                    if (snapshot.connectionState == ConnectionState.waiting)
                      const LinearProgressIndicator()
                    else if (weather == null)
                      Text(tr(context, 'Weather unavailable', 'موسم دستیاب نہیں'))
                    else ...[
                      Text('${weather.tempC}°C • ${weather.rainChance}% '
                          '${tr(context, 'rain chance', 'بارش کا امکان')}'),
                      Text(tr(context, weather.adviceEn, weather.adviceUr)),
                    ],
                  ],
                ),
              ));
            },
          ),
          const SizedBox(height: 12),
          Text(tr(context, "Today's tasks", 'آج کے کام'),
              style: Theme.of(context).textTheme.titleMedium),
          if (tasks.isEmpty)
            Text(tr(context, 'No tasks for today', 'آج کے لیے کوئی کام نہیں')),
          for (final task in tasks)
            ListTile(title: Text(tr(context,
                task['en']?.toString() ?? '', task['ur']?.toString() ?? ''))),
          const SizedBox(height: 12),
          Text(tr(context, 'Features', 'خصوصیات'),
              style: Theme.of(context).textTheme.titleMedium),
          for (final entry in entries)
            ListTile(
              title: Text(entry.$2),
              onTap: () async {
                await Navigator.pushNamed(context, entry.$1);
                if (mounted) setState(() {}); // Refresh tasks after returning.
              },
            ),
        ],
      ),
    );
  }
}
