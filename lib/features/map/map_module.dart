import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/language.dart';
import '../../core/routes.dart';

Future<void> initMap() async {}

final Map<String, WidgetBuilder> mapRoutes = {
  Routes.map: (_) => const ShopDirectoryScreen(),
};

class ShopDirectoryScreen extends StatefulWidget {
  const ShopDirectoryScreen({super.key});

  @override
  State<ShopDirectoryScreen> createState() => _ShopDirectoryScreenState();
}

class _ShopDirectoryScreenState extends State<ShopDirectoryScreen> {
  // Keep the same load when the language switches and the screen rebuilds.
  late final _places = _loadPlaces();

  Future<List<Map<String, String>>> _loadPlaces() async {
    // A bundled file keeps the directory available without internet.
    final json = await rootBundle.loadString('assets/shops/shops.json');
    final rows = jsonDecode(json) as List;
    return [for (final row in rows) Map<String, String>.from(row as Map)];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr(context, 'Shops and advice', 'دکانیں اور زرعی مشورہ')),
      ),
      body: FutureBuilder(
        future: _places,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                tr(
                  context,
                  'Could not load places.',
                  'مقامات کی فہرست لوڈ نہیں ہو سکی۔',
                ),
              ),
            );
          }
          final places = snapshot.data;
          if (places == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView.builder(
            itemCount: places.length,
            itemBuilder: (context, index) {
              final place = places[index];
              final isAdviceOffice = place['type'] == 'expert';
              final type = isAdviceOffice
                  ? tr(
                      context,
                      'Agricultural advice office',
                      'زرعی مشورے کا دفتر',
                    )
                  : tr(context, 'Shop', 'دکان');
              final address = tr(
                context,
                place['addressEn']!,
                place['addressUr']!,
              );
              return ListTile(
                leading: Icon(
                  isAdviceOffice ? Icons.agriculture : Icons.storefront,
                ),
                title: Text(tr(context, place['nameEn']!, place['nameUr']!)),
                subtitle: Text('$type\n$address'),
                isThreeLine: true,
              );
            },
          );
        },
      ),
    );
  }
}
