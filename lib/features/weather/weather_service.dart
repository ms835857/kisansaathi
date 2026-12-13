import '../../core/contracts.dart';
import 'weather_api.dart';
import 'weather_cache.dart';
import 'weather_location.dart';
import 'weather_rules.dart';

typedef WeatherReading = ({
  WeatherForecast forecast,
  bool currentLocation,
  DateTime? savedAt,
});

class OpenMeteoWeatherService implements WeatherService {
  Future<WeatherReading?>? _pending;

  // Home and Weather can open together. Share the location lookup and request.
  Future<WeatherReading?> load() =>
      _pending ??= _load().whenComplete(() => _pending = null);

  Future<WeatherReading?> _load() async {
    try {
      final location = await getWeatherLocation();
      final rawJson = await fetchWeatherRawJson(
        location.latitude,
        location.longitude,
      );
      final forecast = parseWeatherJsonString(rawJson);
      try {
        await saveWeatherCache(rawJson);
      } catch (_) {
        // A storage error should not prevent display of a live forecast.
      }
      return (
        forecast: forecast,
        currentLocation: location.status == LocationStatus.current,
        savedAt: null,
      );
    } catch (_) {
      final cached = loadWeatherCache();
      if (cached == null) return null;
      return (
        forecast: cached.forecast,
        currentLocation: false,
        savedAt: cached.savedAt,
      );
    }
  }

  @override
  Future<WeatherSummary?> today() async {
    final reading = await load();
    if (reading == null || reading.savedAt != null) return null;

    final forecast = reading.forecast;
    final rainChance = forecast.days.isEmpty
        ? 0
        : forecast.days.first.rainChance;
    final advices = evaluateWeatherRules(forecast);
    final locationEn = reading.currentLocation ? '' : 'Islamabad · ';
    final locationUr = reading.currentLocation ? '' : 'اسلام آباد · ';
    final adviceEn = advices.isEmpty
        ? 'No weather alerts'
        : advices.map((a) => a.messageEn).join('. ');
    final adviceUr = advices.isEmpty
        ? 'موسم کی کوئی تنبیہ نہیں'
        : advices.map((a) => a.messageUr).join('۔ ');

    return WeatherSummary(
      forecast.currentTempC,
      rainChance,
      '$locationEn$adviceEn',
      '$locationUr$adviceUr',
    );
  }
}
