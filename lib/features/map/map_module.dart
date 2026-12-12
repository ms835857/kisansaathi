import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/language.dart';
import '../../core/routes.dart';
import '../settings/settings_urdu_theme.dart';
import 'map_place_details.dart';
import 'shop_location_map.dart';

Future<void> initMap() async {}

final Map<String, WidgetBuilder> mapRoutes = {
  Routes.map: (context) {
    final shopId = ModalRoute.settingsOf(context)?.arguments;
    return ShopDirectoryScreen(initialShopId: shopId is String ? shopId : null);
  },
};

class ShopDirectoryScreen extends StatefulWidget {
  const ShopDirectoryScreen({super.key, this.initialShopId});

  final String? initialShopId;

  @override
  State<ShopDirectoryScreen> createState() => _ShopDirectoryScreenState();
}

class _ShopDirectoryScreenState extends State<ShopDirectoryScreen> {
  // Keep the same load when the language switches and the screen rebuilds.
  late final _places = _loadPlaces();

  Future<List<Map<String, Object?>>> _loadPlaces() async {
    // A bundled file keeps the directory available without internet.
    final json = await rootBundle.loadString('assets/shops/shops.json');
    return List<Map<String, Object?>>.from(jsonDecode(json) as List);
  }

  @override
  Widget build(BuildContext context) {
    return SettingsUrduTheme(
      child: Scaffold(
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
            final selected = places
                .where((place) => place['id'] == widget.initialShopId)
                .firstOrNull;
            final directory = selected == null
                ? places
                : [selected, ...places.where((place) => place != selected)];
            return Column(
              children: [
                Expanded(
                  child: ShopLocationMap(
                    places: places,
                    focus: selected == null ? null : mapPointForPlace(selected),
                  ),
                ),
                Expanded(child: _directory(directory)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _directory(List<Map<String, Object?>> places) {
    return ListView.builder(
      itemCount: places.length,
      itemBuilder: (context, index) {
        final place = places[index];
        final isAdviceOffice = place['type'] == 'expert';
        final type = isAdviceOffice
            ? tr(context, 'Agricultural advice office', 'زرعی مشورے کا دفتر')
            : tr(context, 'Shop', 'دکان');
        final address = tr(
          context,
          place['addressEn'] as String,
          place['addressUr'] as String,
        );
        return ListTile(
          selected: place['id'] == widget.initialShopId,
          onTap: () =>
              showMapPlaceDetails(context, place, mapPointForPlace(place)),
          leading: Icon(isAdviceOffice ? Icons.agriculture : Icons.storefront),
          title: Text(
            tr(context, place['nameEn'] as String, place['nameUr'] as String),
          ),
          subtitle: Text('$type\n$address'),
          isThreeLine: true,
        );
      },
    );
  }
}
