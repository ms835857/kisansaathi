import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import 'experts_config.dart';

Future<List<Map<String, Object?>>> loadExperts() async {
  final json = await rootBundle.loadString('assets/experts/experts.json');
  final offices = List<Map<String, Object?>>.from(jsonDecode(json) as List);
  try {
    final response = await http
        .get(Uri.parse(expertsDirectoryUrl))
        .timeout(expertsRequestTimeout);
    if (response.statusCode != 200) return offices;
    return updateExpertPhones(offices, utf8.decode(response.bodyBytes));
  } catch (_) {
    // Published office numbers remain available when the directory is offline.
    return offices;
  }
}

List<Map<String, Object?>> updateExpertPhones(
  List<Map<String, Object?>> offices,
  String html,
) {
  final cells =
      RegExp(r'<td\b[^>]*>(.*?)</td>', dotAll: true, caseSensitive: false)
          .allMatches(html)
          .map((match) => match[1]!)
          .where(
            (cell) => cell.contains('Director of Agriculture (Extension)'),
          );
  return [
    for (final office in offices)
      {
        ...office,
        for (final cell in cells)
          if (cell.contains("${office['cityEn']} Division"))
            if (RegExp(r'\(0(\d{2})\)\s*(\d{7})').firstMatch(cell)
                case final phone?)
              'phone': '+92${phone[1]}${phone[2]}',
      },
  ];
}
