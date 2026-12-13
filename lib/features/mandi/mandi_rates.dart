import 'dart:convert';

import 'package:http/http.dart' as http;

import 'mandi_config.dart';

typedef MandiRate = ({
  String slug,
  String commodity,
  String date,
  num price,
  String unit,
  bool stale,
});

typedef MandiHistory = ({DateTime date, double price});
typedef MandiReport = ({List<MandiRate> rates, List<MandiHistory> history});

Uri mandiSourceUrl(String city, [String crop = '']) => Uri.https(
  mandiHost,
  crop.isEmpty
      ? '/amis/city/$city'
      : '/amis/commodity/${mandiCrops[crop]}/$city',
);

Future<MandiReport> loadMandiRates(String city, [String crop = '']) async {
  final response = await http
      .get(mandiSourceUrl(city, crop))
      .timeout(mandiRequestTimeout);
  if (response.statusCode != 200) {
    throw const FormatException('Market data unavailable.');
  }
  final html = utf8.decode(response.bodyBytes);
  final slug = mandiCrops[crop];
  return (
    rates: parseMandiRates(
      html,
      city,
    ).where((rate) => slug == null || rate.slug == slug).toList(),
    history: slug == null ? <MandiHistory>[] : parseMandiHistory(html, city, slug),
  );
}

List<MandiHistory> parseMandiHistory(String html, String city, String slug) {
  final start = RegExp(
    'commoditySlug:"$slug",commodityName:"[^"]+",citySlug:"$city",'
    r'cityName:"[^"]+",unit:"[^"]+",points:\[([^\]]*)\]',
  ).firstMatch(html);
  if (start == null) return [];
  final points = RegExp(
    r'\{date:"(\d{4}-\d{2}-\d{2})",min:[^,]+,max:[^,]+,fqp:([^,]+),',
  );
  return [
    for (final point in points.allMatches(start[1]!))
      if (double.tryParse(point[2]!) case final double price)
        if (price > 0) (date: DateTime.parse(point[1]!), price: price),
  ]..sort((a, b) => a.date.compareTo(b.date));
}

List<MandiRate> parseMandiRates(String html, String city) {
  // The public city page includes published AMIS rows in its page data.
  final rows = RegExp(
    r'\{commoditySlug:("[^"]+"),commodityName:("(?:[^"\\]|\\.)*"),'
    r'citySlug:"([a-z0-9-]+)",cityName:"[^"]+",'
    r'priceDate:"(\d{4}-\d{2}-\d{2})",min:[^,]+,max:[^,]+,'
    r'fqp:([^,]+),avgPrice:[^,]+,quantity:[^,]+,unit:("[^"]+"),'
    r'source:"[^"]+",isStale:(true|false)\}',
  );
  final rates = [
    for (final match in rows.allMatches(html))
      if (match[3] == city)
        if (num.tryParse(match[5]!) case final num price)
          if (price > 0)
            (
              slug: jsonDecode(match[1]!) as String,
              commodity: jsonDecode(match[2]!) as String,
              date: match[4]!,
              price: price,
              unit: jsonDecode(match[6]!) as String,
              stale: match[7] == 'true',
            ),
  ];
  rates.sort((a, b) => b.date.compareTo(a.date));
  // A commodity page can include the same current row in related markets.
  final seen = <String>{};
  return rates.where((rate) => seen.add(rate.slug)).toList()
    ..sort((a, b) => a.commodity.compareTo(b.commodity));
}
