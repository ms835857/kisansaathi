import 'package:hive_ce/hive.dart';

import 'weather_api.dart';
import 'weather_config.dart';

class CachedWeather {
  final WeatherForecast forecast;
  final DateTime savedAt;

  const CachedWeather({required this.forecast, required this.savedAt});
}

const String _lastGoodKey = 'last_good';

// Saves raw API JSON as a plain Map so offline mode works without Hive adapters.
Future<void> saveWeatherCache(String rawJson) async {
  if (!Hive.isBoxOpen(weatherBoxName)) return;
  final box = Hive.box(weatherBoxName);
  await box.put(_lastGoodKey, {
    'json': rawJson,
    'savedAt': DateTime.now().toIso8601String(),
  });
}

CachedWeather? loadWeatherCache() {
  if (!Hive.isBoxOpen(weatherBoxName)) return null;
  final box = Hive.box(weatherBoxName);
  final raw = box.get(_lastGoodKey);
  if (raw is! Map) return null;

  final jsonText = raw['json'];
  final savedAtText = raw['savedAt'];
  if (jsonText is! String || savedAtText is! String) return null;

  try {
    return CachedWeather(
      forecast: parseWeatherJsonString(jsonText),
      savedAt: DateTime.parse(savedAtText),
    );
  } catch (_) {
    return null;
  }
}
