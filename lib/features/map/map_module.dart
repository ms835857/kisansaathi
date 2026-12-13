import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/farm_ui.dart';
import '../../core/language.dart';
import '../../core/routes.dart';
import '../offline/offline_module.dart';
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
  late final _connection = connectionStates();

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
            return StreamBuilder(
              stream: _connection,
              builder: (context, connection) {
                final offline = isOffline(connection.data);
                return Column(
                  children: [
                    if (offline)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: FarmNotice(
                          tr(
                            context,
                            'Map unavailable offline',
                            'آف لائن نقشہ دستیاب نہیں',
                          ),
                          detail: tr(
                            context,
                            'Saved shops are listed below.',
                            'محفوظ دکانیں نیچے درج ہیں۔',
                          ),
                          warning: true,
                        ),
                      )
                    else
                      Flexible(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: ShopLocationMap(
                              places: places,
                              focus: selected == null
                                  ? null
                                  : mapPointForPlace(selected),
                            ),
                          ),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 5,
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: FarmHeading(
                          tr(
                            context,
                            'Saved shop list',
                            'محفوظ دکانوں کی فہرست',
                          ),
                        ),
                      ),
                    ),
                    Expanded(child: _directory(directory)),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _directory(List<Map<String, Object?>> places) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      separatorBuilder: (_, _) => const SizedBox(height: 8),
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
        return Card(
          child: ListTile(
            selected: place['id'] == widget.initialShopId,
            onTap: () =>
                showMapPlaceDetails(context, place, mapPointForPlace(place)),
            leading: Icon(
              isAdviceOffice ? Icons.agriculture : Icons.storefront,
            ),
            title: Text(
              tr(context, place['nameEn'] as String, place['nameUr'] as String),
            ),
            subtitle: Text('$type\n$address'),
            isThreeLine: true,
          ),
        );
      },
    );
  }
}
