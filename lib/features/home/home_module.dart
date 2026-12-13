import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import '../../core/contracts.dart';
import '../../core/farm_ui.dart';
import '../../core/language.dart';
import '../../core/routes.dart';
import '../../core/services.dart';
import '../offline/offline_module.dart';
import 'home_weather_card.dart';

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
        if (DateTime.tryParse(task['date']?.toString() ?? '')
            case final DateTime date)
          if (DateUtils.isSameDay(date, now) && task['done'] != true) task,
    ];
  }

  Future<void> _open(String route) async {
    await Navigator.pushNamed(context, route);
    if (mounted) {
      setState(() {}); // A task may have changed on the other screen.
    }
  }

  @override
  Widget build(BuildContext context) {
    final tools = [
      (
        Routes.fields,
        tr(context, 'My fields', 'میرے کھیت'),
        Icons.local_florist,
      ),
      (
        Routes.scan,
        tr(context, 'Scan a leaf', 'پتے کا اسکین'),
        Icons.center_focus_strong,
      ),
      (Routes.weather, tr(context, 'Weather', 'موسم'), Icons.cloud),
      (Routes.schedule, tr(context, 'Schedule', 'شیڈول'), Icons.calendar_today),
      (
        Routes.mandi,
        tr(context, 'Mandi rates', 'منڈی کے نرخ'),
        Icons.show_chart,
      ),
      (Routes.expenses, tr(context, 'Expenses', 'اخراجات'), Icons.receipt_long),
      (
        Routes.cropGuide,
        tr(context, 'Crop guide', 'فصلوں کی رہنمائی'),
        Icons.grass,
      ),
      (
        Routes.watering,
        tr(context, 'Watering timer', 'آبپاشی کا ٹائمر'),
        Icons.timer,
      ),
      (Routes.experts, tr(context, 'Experts', 'زرعی ماہرین'), Icons.person),
      (Routes.map, tr(context, 'Shops map', 'دکانوں کا نقشہ'), Icons.map),
      (Routes.store, tr(context, 'Farm store', 'زرعی دکان'), Icons.storefront),
    ];
    final tasks = _todayTasks();
    final locale = MaterialLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(tr(context, 'KisanSaathi', 'کسان ساتھی')),
        leading: const Icon(Icons.local_florist, color: forest),
        actions: [
          IconButton(
            tooltip: tr(context, 'Settings', 'ترتیبات'),
            icon: const Icon(Icons.settings),
            onPressed: () => _open(Routes.settings),
          ),
        ],
      ),
      body: FarmList(
        children: [
          const OfflineBanner(),
          FarmHeading(
            tr(context, 'Your farm today', 'آج آپ کے کھیت میں'),
            detail: locale.formatFullDate(DateTime.now()),
          ),
          HomeWeatherCard(
            forecast: _weather,
            onTap: () => _open(Routes.weather),
          ),
          if (Services.weather is FakeWeatherService)
            Text(
              tr(context, 'Sample data', 'نمونہ ڈیٹا'),
              style: const TextStyle(color: muted),
            ),
          FarmHeading(tr(context, "Today's tasks", 'آج کے کام')),
          if (tasks.isEmpty)
            Text(tr(context, 'No tasks for today', 'آج کے لیے کوئی کام نہیں')),
          for (final task in tasks)
            Card(
              child: ListTile(
                leading: const Icon(Icons.water_drop_outlined),
                title: Text(
                  tr(
                    context,
                    task['en']?.toString() ?? '',
                    task['ur']?.toString() ?? '',
                  ),
                ),
                subtitle: Text(task['fieldName']?.toString() ?? ''),
                onTap: () => _open(Routes.schedule),
              ),
            ),
          FarmHeading(tr(context, 'Farm tools', 'کھیت کے اوزار')),
          for (var index = 0; index < tools.length; index += 2)
            Row(
              children: [
                for (var column = 0; column < 2; column++) ...[
                  if (column > 0) const SizedBox(width: 12),
                  Expanded(
                    child: index + column >= tools.length
                        ? const SizedBox()
                        : _tool(tools[index + column], index == 0),
                  ),
                ],
              ],
            ),
        ],
      ),
      bottomNavigationBar: const FarmNavigation(0),
    );
  }

  Widget _tool((String, String, IconData) tool, bool featured) => Card(
    color: featured ? leaf : cream,
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => _open(tool.$1),
      child: Padding(
        padding: const EdgeInsets.all(11),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: featured ? forest : leaf,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(tool.$3, color: featured ? lime : forest, size: 20),
            ),
            const SizedBox(height: 4),
            Text(tool.$2, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    ),
  );
}
