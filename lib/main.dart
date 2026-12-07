import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'core/config.dart';
import 'core/language.dart';
import 'core/routes.dart';
import 'features/auth/auth_module.dart';
import 'features/disease/disease_module.dart';
import 'features/experts/experts_module.dart';
import 'features/expense/expense_module.dart';
import 'features/fields/fields_module.dart';
import 'features/home/home_module.dart';
import 'features/mandi/mandi_module.dart';
import 'features/map/map_module.dart';
import 'features/offline/offline_module.dart';
import 'features/schedule/schedule_module.dart';
import 'features/settings/settings_module.dart';
import 'features/store/store_module.dart';
import 'features/voice/voice_module.dart';
import 'features/weather/weather_module.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await initAuth();
  await initHome();
  await initFields();
  await initSchedule();
  await initDisease();
  await initWeather();
  await initMandi();
  await initExpense();
  await initOffline();
  await initExperts();
  await initMap();
  await initStore();
  await initSettings();
  await initVoice();
  runApp(ChangeNotifierProvider(
    create: (_) => LanguageState(),
    child: const KisanSaathiApp(),
  ));
}

class KisanSaathiApp extends StatelessWidget {
  const KisanSaathiApp({super.key});

  @override
  Widget build(BuildContext context) {
    final isUrdu = context.watch<LanguageState>().isUrdu;
    return MaterialApp(
      title: appTitle,
      locale: Locale(isUrdu ? 'ur' : 'en'),
      supportedLocales: const [Locale('en'), Locale('ur')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      initialRoute: Routes.home,
      routes: {
        ...authRoutes, ...homeRoutes, ...fieldsRoutes, ...scheduleRoutes,
        ...diseaseRoutes, ...weatherRoutes, ...mandiRoutes, ...expenseRoutes,
        ...expertsRoutes, ...mapRoutes, ...storeRoutes, ...settingsRoutes,
        ...voiceRoutes,
      },
    );
  }
}
