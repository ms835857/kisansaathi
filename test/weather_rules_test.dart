import 'package:flutter_test/flutter_test.dart';
import 'package:kisansaathi/features/weather/weather_api.dart';
import 'package:kisansaathi/features/weather/weather_rules.dart';

void main() {
  test('triggers rain alert when tomorrow rain chance exceeds 60%', () {
    const forecast = WeatherForecast(
      currentTempC: 24,
      currentWindKmh: 10,
      days: [
        DailyWeather(
          date: '2026-12-13',
          maxTempC: 26,
          minTempC: 14,
          rainChance: 10,
          maxWindKmh: 12,
        ),
        DailyWeather(
          date: '2026-12-14',
          maxTempC: 22,
          minTempC: 13,
          rainChance: 75,
          maxWindKmh: 15,
        ),
      ],
    );

    final advices = evaluateWeatherRules(forecast);
    expect(advices.length, 1);
    expect(advices.first.messageEn, 'Rain tomorrow, do not water today');
  });

  test('triggers frost, heat, and wind alerts from thresholds', () {
    const frostForecast = WeatherForecast(
      currentTempC: 4,
      currentWindKmh: 35,
      days: [
        DailyWeather(
          date: '2026-12-13',
          maxTempC: 42,
          minTempC: 2,
          rainChance: 0,
          maxWindKmh: 35,
        ),
      ],
    );

    final messages = evaluateWeatherRules(frostForecast).map((a) => a.messageEn);
    expect(messages, containsAll(['Frost alert', 'Water in morning or evening', 'Do not spray']));
  });

  test('returns empty advice list on calm moderate weather', () {
    const calmForecast = WeatherForecast(
      currentTempC: 25,
      currentWindKmh: 12,
      days: [
        DailyWeather(
          date: '2026-12-13',
          maxTempC: 30,
          minTempC: 15,
          rainChance: 10,
          maxWindKmh: 14,
        ),
        DailyWeather(
          date: '2026-12-14',
          maxTempC: 29,
          minTempC: 14,
          rainChance: 20,
          maxWindKmh: 12,
        ),
      ],
    );

    expect(evaluateWeatherRules(calmForecast), isEmpty);
  });
}
