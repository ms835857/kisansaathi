import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'core/config.dart';
import 'core/farm_ui.dart';
import 'core/language.dart';
import 'core/routes.dart';
import 'features/auth/auth_module.dart';
import 'features/auth/auth_config.dart';
import 'features/auth/profile_screen.dart';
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
import 'features/settings/settings_config.dart';
import 'features/store/store_module.dart';
import 'features/voice/voice_module.dart';
import 'features/voice/voice_shortcut.dart';
import 'features/weather/weather_module.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Firebase must be ready before the login feature uses it.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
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
  final profile = Hive.box<String>('profile');
  final signedIn = FirebaseAuth.instance.currentUser != null;
  final needsProfile =
      useRealAuth &&
      signedIn &&
      (profile.get('name') == null || profile.get('city') == null);
  final needsLogin = useRealAuth && (!signedIn || needsProfile);
  runApp(
    ChangeNotifierProvider(
      create: (_) => createSavedLanguageState(),
      child: KisanSaathiApp(
        startRoute: needsLogin ? Routes.login : Routes.home,
        needsProfile: needsProfile,
      ),
    ),
  );
}

class KisanSaathiApp extends StatefulWidget {
  final String startRoute;
  final bool needsProfile;
  const KisanSaathiApp({
    super.key,
    this.startRoute = Routes.home,
    this.needsProfile = false,
  });

  @override
  State<KisanSaathiApp> createState() => _KisanSaathiAppState();
}

class _KisanSaathiAppState extends State<KisanSaathiApp> {
  final _voice = VoiceShortcutObserver();

  @override
  void dispose() {
    _voice.state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isUrdu = context.watch<LanguageState>().isUrdu;
    return MaterialApp(
      title: appTitle,
      theme: farmTheme(isUrdu ? settingsUrduFontFamily : null),
      locale: Locale(isUrdu ? 'ur' : 'en'),
      supportedLocales: const [Locale('en'), Locale('ur')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      initialRoute: widget.startRoute,
      navigatorObservers: [_voice],
      builder: (context, child) =>
          VoiceShortcut(observer: _voice, child: child!),
      routes: {
        ...authRoutes,
        ...homeRoutes,
        ...fieldsRoutes,
        ...scheduleRoutes,
        ...diseaseRoutes,
        ...weatherRoutes,
        ...mandiRoutes,
        ...expenseRoutes,
        ...expertsRoutes,
        ...mapRoutes,
        ...storeRoutes,
        ...settingsRoutes,
        ...voiceRoutes,
        if (widget.needsProfile) Routes.login: (_) => const ProfileScreen(),
      },
    );
  }
}
