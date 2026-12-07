import 'package:flutter/material.dart';
import '../../core/language.dart';
import '../../core/routes.dart';

Future<void> initHome() async {}
final Map<String, WidgetBuilder> homeRoutes = {
  Routes.home: (_) => const HomeScreen(),
};

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final entries = [
      (Routes.login, tr(context, 'Login', 'لاگ ان')),
      (Routes.fields, tr(context, 'Fields', 'کھیت')),
      (Routes.cropGuide, tr(context, 'Crop guide', 'فصل کی رہنمائی')),
      (Routes.schedule, tr(context, 'Schedule', 'شیڈول')),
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
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'KisanSaathi', 'کسان ساتھی'))),
      body: ListView(children: [
        ListTile(title: Text(tr(context, 'Sample screens', 'نمونہ اسکرینیں'))),
        for (final entry in entries)
          ListTile(
            title: Text(entry.$2),
            onTap: () => Navigator.pushNamed(context, entry.$1),
          ),
      ]),
    );
  }
}
