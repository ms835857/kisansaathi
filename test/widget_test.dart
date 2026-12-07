import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:kisansaathi/core/language.dart';
import 'package:kisansaathi/core/routes.dart';
import 'package:kisansaathi/main.dart';

void main() {
  testWidgets('home opens weather placeholder', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => LanguageState(),
        child: const KisanSaathiApp(),
      ),
    );
    await tester.tap(find.text('Weather'));
    await tester.pumpAndSettle();
    expect(find.text('Sample screen. Feature coming soon.'), findsOneWidget);
    expect(find.byType(Scaffold), findsOneWidget);
  });

  testWidgets('all feature routes open', (tester) async {
    await tester.pumpWidget(ChangeNotifierProvider(
      create: (_) => LanguageState(),
      child: const KisanSaathiApp(),
    ));
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    for (final route in [
      Routes.login, Routes.fields, Routes.cropGuide, Routes.schedule,
      Routes.scan, Routes.weather, Routes.mandi, Routes.expenses,
      Routes.experts, Routes.map, Routes.store, Routes.settings, Routes.voice,
    ]) {
      navigator.pushNamed(route);
      await tester.pumpAndSettle();
      expect(find.byType(Scaffold), findsOneWidget);
      navigator.pop();
      await tester.pumpAndSettle();
    }
  });
}
