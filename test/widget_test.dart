import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:kisansaathi/core/language.dart';
import 'package:kisansaathi/core/routes.dart';
import 'package:kisansaathi/main.dart';

void main() {
  late Directory testData;

  setUpAll(() async {
    // Widget tests skip main(), so open the same box used by Fields.
    testData = await Directory.systemTemp.createTemp('kisansaathi-fields-');
    Hive.init(testData.path);
    await Hive.openBox<Map>('fields');
    await Hive.openBox<Map>('tasks');
    await Hive.openBox<String>('watering_timer');
  });

  tearDownAll(() async {
    await Hive.close();
    await testData.delete(recursive: true);
  });

  testWidgets('home opens the labeled sample forecast', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => LanguageState(),
        child: const KisanSaathiApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Weather'), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Weather'));
    await tester.pumpAndSettle();
    expect(find.text('Sample data'), findsOneWidget);
    expect(find.byType(Scaffold), findsOneWidget);
  });

  testWidgets('all feature routes open', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => LanguageState(),
        child: const KisanSaathiApp(),
      ),
    );
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    for (final route in [
      Routes.login,
      Routes.fields,
      Routes.cropGuide,
      Routes.schedule,
      Routes.watering,
      Routes.scan,
      Routes.weather,
      Routes.mandi,
      Routes.expenses,
      Routes.experts,
      Routes.map,
      Routes.store,
      Routes.settings,
      Routes.voice,
    ]) {
      navigator.pushNamed(route);
      await tester.pumpAndSettle();
      expect(find.byType(Scaffold), findsOneWidget);
      expect(
        find.widgetWithText(FilledButton, 'Voice'),
        route == Routes.login || route == Routes.voice
            ? findsNothing
            : findsOneWidget,
      );
      navigator.pop();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('one tap starts Urdu voice on an unnamed detail page', (
    tester,
  ) async {
    const speech = MethodChannel('plugin.csdcorp.com/speech_to_text');
    final messenger = tester.binding.defaultBinaryMessenger;
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(speech, (call) async {
      calls.add(call);
      return switch (call.method) {
        'initialize' || 'listen' => true,
        'locales' => ['en_PK:English', 'ur_PK:Urdu'],
        _ => null,
      };
    });
    addTearDown(() => messenger.setMockMethodCallHandler(speech, null));
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => LanguageState()..setUrdu(true),
        child: const KisanSaathiApp(),
      ),
    );
    await tester.pumpAndSettle();
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('Detail page')),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'آواز'));
    await tester.pumpAndSettle();
    final listen = calls.singleWhere((call) => call.method == 'listen');
    expect(listen.arguments['localeId'], 'ur_PK');
    expect(find.text('سن رہا ہے…'), findsOneWidget);

    await messenger.handlePlatformMessage(
      speech.name,
      const StandardMethodCodec().encodeMethodCall(
        const MethodCall(
          'textRecognition',
          '{"alternates":[{"recognizedWords":"موسم","confidence":1.0}],"resultType":2}',
        ),
      ),
      (_) {},
    );
    await tester.pumpAndSettle();
    expect(find.text('موسم'), findsOneWidget);
    expect(find.text('سن رہا ہے…'), findsNothing);
    navigator.pop();
    await tester.pumpAndSettle();
    expect(find.text('Detail page'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'آواز'), findsOneWidget);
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
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => LanguageState(),
        child: const KisanSaathiApp(),
      ),
    );
    expect(find.text('Inspect wheat'), findsOneWidget);
    expect(find.text('Sample data'), findsOneWidget);
  });

  testWidgets('watering screen restores a saved running timer', (tester) async {
    await tester.runAsync(() async {
      await Hive.box<String>('watering_timer').put(
        'end',
        DateTime.now().add(const Duration(minutes: 2)).toIso8601String(),
      );
    });
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => LanguageState(),
        child: const KisanSaathiApp(startRoute: Routes.watering),
      ),
    );
    expect(find.text('Running'), findsOneWidget);
    expect(find.text('Stop'), findsOneWidget);
    await tester.pumpWidget(const SizedBox()); // Dispose the screen's ticker.
    await tester.runAsync(
      () => Hive.box<String>('watering_timer').delete('end'),
    );
  });
}
