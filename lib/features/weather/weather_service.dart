import '../../core/contracts.dart';
import 'weather_api.dart';
import 'weather_cache.dart';
import 'weather_location.dart';
import 'weather_rules.dart';

class OpenMeteoWeatherService implements WeatherService {
  @override
  Future<WeatherSummary?> today() async {
    WeatherForecast? forecast;
    try {
      final location = await getWeatherLocation();
      final rawJson = await fetchWeatherRawJson(
        location.latitude,
        location.longitude,
      );
      await saveWeatherCache(rawJson);
      forecast = parseWeatherJsonString(rawJson);
    } catch (_) {
      // Fall back to last cached forecast when offline or timed out.
      forecast = loadWeatherCache()?.forecast;
    }

    if (forecast == null) return null;

    final rainChance =
        forecast.days.length > 1 ? forecast.days[1].rainChance : 0;
    final advices = evaluateWeatherRules(forecast);
    final adviceEn = advices.isEmpty
        ? 'No weather alerts'
        : advices.map((a) => a.messageEn).join('. ');
    final adviceUr = advices.isEmpty
        ? 'موسم کی کوئی تنبیہ نہیں'
        : advices.map((a) => a.messageUr).join('۔ ');

    return WeatherSummary(forecast.currentTempC, rainChance, adviceEn, adviceUr);
  }
}
