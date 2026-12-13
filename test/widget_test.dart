import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:kisansaathi/core/language.dart';
import 'package:kisansaathi/core/routes.dart';
import 'package:kisansaathi/features/weather/weather_screen.dart';
import 'package:kisansaathi/main.dart';

void main() {
  late Directory testData;

  setUp(() {
    // Home and Weather use the Android connectivity plugin.
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/connectivity'),
      (_) async => ['none'],
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/connectivity_status'),
      (_) async => null,
    );
  });

  setUpAll(() async {
    // Widget tests skip main(), so open the same box used by Fields.
    testData = await Directory.systemTemp.createTemp('kisansaathi-fields-');
    Hive.init(testData.path);
    await Hive.openBox<Map>('fields');
    await Hive.openBox<Map>('tasks');
    await Hive.openBox('expenses');
    await Hive.openBox<String>('watering_timer');
  });

  tearDownAll(() async {
    await Hive.close();
    await testData.delete(recursive: true);
  });

  testWidgets('home shows the offline banner and opens Weather', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => LanguageState(),
        child: const KisanSaathiApp(),
      ),
    );
    await tester.pump();
    expect(find.text('Offline mode'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Weather'), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Weather'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(WeatherScreen), findsOneWidget);
    expect(find.text('Demo mode'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('all feature routes open', (tester) async {
    await tester.pumpWidget(ChangeNotifierProvider(
      create: (_) => LanguageState(),
      child: const KisanSaathiApp(),
    ));
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    for (final route in [
      Routes.login, Routes.fields, Routes.cropGuide, Routes.schedule,
      Routes.watering,
      Routes.scan, Routes.weather, Routes.mandi, Routes.expenses,
      Routes.experts, Routes.map, Routes.store, Routes.settings, Routes.voice,
    ]) {
      navigator.pushNamed(route);
      // Route transitions finish even if a screen is still loading data.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(navigator.canPop(), isTrue, reason: route);
      final currentScaffolds = tester
          .elementList(find.byType(Scaffold))
          .where((element) {
        final page = ModalRoute.of(element);
        return page?.settings.name == route && page?.isCurrent == true;
      });
      expect(currentScaffolds, hasLength(1), reason: route);
      expect(tester.takeException(), isNull, reason: route);
      navigator.pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }
  });

  testWidgets('home shows an unfinished task dated today', (tester) async {
    await tester.runAsync(() async {
      await Hive.box<Map>('tasks').put('today-test', {
        'date': DateTime.now().toIso8601String(),
        'done': false,
        'en': 'Inspect wheat',
        'ur': 'گندم دیکھیں',
      });
    });
    await tester.pumpWidget(ChangeNotifierProvider(
      create: (_) => LanguageState(),
      child: const KisanSaathiApp(),
    ));
    expect(find.text('Inspect wheat'), findsOneWidget);
    expect(find.text('Sample data'), findsOneWidget);
  });

  testWidgets('watering screen restores a saved running timer', (tester) async {
    await tester.runAsync(() async {
      await Hive.box<String>('watering_timer').put('end',
          DateTime.now().add(const Duration(minutes: 2)).toIso8601String());
    });
    await tester.pumpWidget(ChangeNotifierProvider(
      create: (_) => LanguageState(),
      child: const KisanSaathiApp(startRoute: Routes.watering),
    ));
    expect(find.text('Running'), findsOneWidget);
    expect(find.text('Stop'), findsOneWidget);
    await tester.pumpWidget(const SizedBox()); // Dispose the screen's ticker.
    await tester.runAsync(() => Hive.box<String>('watering_timer').delete('end'));
  });
}
