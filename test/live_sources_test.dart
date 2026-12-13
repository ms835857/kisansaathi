import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kisansaathi/features/experts/experts_directory.dart';
import 'package:kisansaathi/features/mandi/mandi_rates.dart';
import 'package:kisansaathi/features/store/store_product.dart';
import 'package:kisansaathi/features/voice/voice_config.dart';
import 'package:kisansaathi/core/routes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('wholesale rows keep date and published unit and skip non-prices', () {
    const html = '''
{commoditySlug:"wheat",commodityName:"Wheat",citySlug:"lahore",cityName:"Lahore",priceDate:"2026-12-10",min:7100,max:7500,fqp:7300,avgPrice:7300,quantity:null,unit:"Rs/100Kg",source:"ViewPrices",isStale:true}
{commoditySlug:"tomato",commodityName:"Tomato",citySlug:"lahore",cityName:"Lahore",priceDate:"2026-12-10",min:null,max:null,fqp:null,avgPrice:null,quantity:null,unit:"Rs/100Kg",source:"ViewPrices",isStale:false}
''';
    final rate = parseMandiRates(html, 'lahore').single;
    expect(rate.price, 7300);
    expect(rate.date, '2026-12-10');
    expect(rate.unit, 'Rs/100Kg');
    expect(rate.stale, isTrue);
    expect(parseMandiRates(html, 'multan'), isEmpty);
  });

  test('published expert directory updates only the matching office', () {
    final offices = <Map<String, Object?>>[
      {'cityEn': 'Rawalpindi', 'phone': '+92510000000'},
      {'cityEn': 'Lahore', 'phone': '+92420000000'},
    ];
    final updated = updateExpertPhones(offices, '''
      <td><p>Director of Agriculture (Extension)<br />
      Rawalpindi Division<br />Phone: (051) 9292058</p></td>''');
    expect(updated.first['phone'], '+92519292058');
    expect(updated.last['phone'], offices.last['phone']);
  });

  test('store has 50 sourced items and cart link preserves quantity', () async {
    final raw = await rootBundle.loadString('assets/store/products.json');
    final rows = List<Map<String, dynamic>>.from(jsonDecode(raw) as List);
    expect(rows.map((row) => row['id']).toSet().length, 50);
    final product = StoreProduct.fromJson(rows.first);
    expect(product.retailerLink(2).queryParameters, {
      'add-to-cart': '${product.id}',
      'quantity': '2',
    });
    expect(
      rows.every((row) => Uri.parse(row['photo'] as String).isAbsolute),
      isTrue,
    );
  });

  test('Urdu recognizer spelling variants map to the intended feature', () {
    expect(voiceRouteFor('دُكان دکھائیں'), Routes.map);
    expect(voiceRouteFor('منڈی کے نرخ'), Routes.mandi);
    expect(voiceRouteFor('مَوسم'), Routes.weather);
  });
}
