import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:kisansaathi/core/language.dart';
import 'package:kisansaathi/core/routes.dart';
import 'package:kisansaathi/features/map/map_place_details.dart';
import 'package:kisansaathi/features/store/store_product.dart';
import 'package:kisansaathi/features/store/store_product_screen.dart';
import 'package:latlong2/latlong.dart';
import 'package:kisansaathi/main.dart';

// Return immediately instead of waiting for city or merchant timeouts in fake time.
void liveWidgetTest(String name, WidgetTesterCallback callback) {
  testWidgets(name, (tester) {
    final messenger = tester.binding.defaultBinaryMessenger;
    const geo = [
      MethodChannel('flutter.baseflow.com/geolocator'),
      MethodChannel('flutter.baseflow.com/geolocator_android'),
    ];
    for (final channel in geo) {
      messenger.setMockMethodCallHandler(
        channel,
        (_) => SynchronousFuture(false),
      );
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    }
    return http.runWithClient(() => callback(tester), _WidgetHttpClient.new);
  });
}

class _WidgetHttpClient extends http.BaseClient {
  @override
  Future<http.Response> get(Uri url, {Map<String, String>? headers}) {
    if (url.host != 'api.open-meteo.com') {
      return SynchronousFuture(http.Response('', 503));
    }
    return SynchronousFuture(
      http.Response('''{
      "current": {"temperature_2m": 25, "wind_speed_10m": 10},
      "daily": {
        "time": ["2026-12-13"],
        "temperature_2m_max": [28],
        "temperature_2m_min": [12],
        "precipitation_probability_max": [10],
        "wind_speed_10m_max": [15]
      }
    }''', 200),
    );
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      throw UnsupportedError('The widget tests only use GET.');
}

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

  liveWidgetTest('home opens the live forecast without a demo switch', (
    tester,
  ) async {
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
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expect(find.text('Current weather'), findsOneWidget);
    expect(find.text('25.0 °C'), findsOneWidget);
    expect(find.text('Demo mode'), findsNothing);
    expect(find.byType(Scaffold), findsOneWidget);
  });

  liveWidgetTest('all feature routes open', (tester) async {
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
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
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

  liveWidgetTest('shop card opens the address and routing actions', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => LanguageState(),
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => showMapPlaceDetails(context, {
                  'nameEn': 'Garden Centre',
                  'nameUr': 'گارڈن سینٹر',
                  'addressEn': 'Islamabad',
                  'addressUr': 'اسلام آباد',
                }, const LatLng(33.68, 73.05)),
                child: const Text('Open shop'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open shop'));
    await tester.pumpAndSettle();
    expect(find.text('Garden Centre'), findsOneWidget);
    expect(find.text('Copy address'), findsOneWidget);
    expect(find.text('Show driving route'), findsOneWidget);
  });

  liveWidgetTest('adding a product shows a confirmation', (tester) async {
    var added = false;
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => LanguageState(),
        child: MaterialApp(
          home: StoreProductScreen(
            product: const StoreProduct(
              id: 427,
              nameEn: 'Okra seeds',
              nameUr: 'بھنڈی کے بیج',
              category: 'seed',
              price: 50,
              photo: 'https://seedbeej.pk/okra.jpg',
              url: 'https://seedbeej.pk/product/okra-seeds/',
              simple: true,
            ),
            onAdd: () => added = true,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Add to cart'));
    await tester.pump();
    expect(added, isTrue);
    expect(find.text('Added to your cart.'), findsOneWidget);
  });

  liveWidgetTest('one tap starts Urdu voice on an unnamed detail page', (
    tester,
  ) async {
    const speech = MethodChannel('plugin.csdcorp.com/speech_to_text');
    final messenger = tester.binding.defaultBinaryMessenger;
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(speech, (call) async {
      calls.add(call);
      return switch (call.method) {
        'initialize' || 'listen' => true,
        'locales' => ['en_PK:English'],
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
    await tester.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 3),
    );
    expect(find.text('موسم'), findsOneWidget);
    expect(find.text('سن رہا ہے…'), findsNothing);
    navigator.pop();
    await tester.pumpAndSettle();
    expect(find.text('Detail page'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'آواز'), findsOneWidget);
  });

  liveWidgetTest('home shows an unfinished task dated today', (tester) async {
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

  liveWidgetTest('watering screen restores a saved running timer', (
    tester,
  ) async {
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
