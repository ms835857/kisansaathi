import 'package:hive_ce_flutter/hive_flutter.dart';

import '../../core/contracts.dart';

class HiveFieldService implements FieldService {
  Box<Map> get _box => Hive.box<Map>('fields');

  @override
  List<FieldCrop> all() => [
    for (final key in _box.keys)
      if (_box.get(key) case final Map data)
        FieldCrop(
          key.toString(),
          data['name'] as String,
          data['crop'] as String,
          DateTime.parse(data['sowingDate'] as String),
        ),
  ];

  Future<String> add({required String name, required double area,
      required String soilType, required String crop,
      required DateTime sowingDate}) async {
    // A plain Map keeps the saved data simple for the viva.
    final id = await _box.add({
      'name': name,
      'area': area,
      'soilType': soilType,
      'crop': crop,
      'sowingDate': sowingDate.toIso8601String(),
    });
    return id.toString();
  }

  Map? details(String id) => _box.get(int.tryParse(id));

  Future<void> delete(String id) => _box.delete(int.parse(id));
}

final fieldStore = HiveFieldService();
