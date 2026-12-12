import 'dart:convert';

import 'package:http/http.dart' as http;

import 'weather_config.dart';

class DailyWeather {
  final String date;
  final double maxTempC;
  final double minTempC;
  final int rainChance;
  final double maxWindKmh;

  const DailyWeather({
    required this.date,
    required this.maxTempC,
    required this.minTempC,
    required this.rainChance,
    required this.maxWindKmh,
  });
}

class WeatherForecast {
  final double currentTempC;
  final double currentWindKmh;
  final List<DailyWeather> days;

  const WeatherForecast({
    required this.currentTempC,
    required this.currentWindKmh,
    required this.days,
  });
}

// Separate parser so live API responses, Hive cache, and demo JSON share one path.
WeatherForecast parseWeatherJson(Map<String, dynamic> json) {
  final current = json['current'] as Map<String, dynamic>;
  final daily = json['daily'] as Map<String, dynamic>;

  final dates = daily['time'] as List<dynamic>;
  final maxTemps = daily['temperature_2m_max'] as List<dynamic>;
  final minTemps = daily['temperature_2m_min'] as List<dynamic>;
  final rainChances = daily['precipitation_probability_max'] as List<dynamic>;
  final maxWinds = daily['wind_speed_10m_max'] as List<dynamic>;

  final days = <DailyWeather>[];
  for (var i = 0; i < dates.length; i++) {
    days.add(
      DailyWeather(
        date: dates[i] as String,
        maxTempC: (maxTemps[i] as num).toDouble(),
        minTempC: (minTemps[i] as num).toDouble(),
        rainChance: (rainChances[i] as num?)?.toInt() ?? 0,
        maxWindKmh: (maxWinds[i] as num).toDouble(),
      ),
    );
  }

  return WeatherForecast(
    currentTempC: (current['temperature_2m'] as num).toDouble(),
    currentWindKmh: (current['wind_speed_10m'] as num).toDouble(),
    days: days,
  );
}

WeatherForecast parseWeatherJsonString(String rawJson) {
  final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
  return parseWeatherJson(decoded);
}

// Returns raw JSON string so the caller can both parse it and cache it in Hive.
Future<String> fetchWeatherRawJson(double latitude, double longitude) async {
  final uri = Uri.https(openMeteoHost, openMeteoPath, {
    'latitude': latitude.toString(),
    'longitude': longitude.toString(),
    'current': 'temperature_2m,wind_speed_10m',
    'daily':
        'temperature_2m_max,temperature_2m_min,precipitation_probability_max,wind_speed_10m_max',
    'timezone': 'auto',
    'forecast_days': forecastDays.toString(),
  });

  // Timeout stops the screen from loading forever on a slow or dead network.
  final response = await http.get(uri).timeout(weatherRequestTimeout);
  if (response.statusCode != 200) {
    throw Exception('Weather request failed (${response.statusCode})');
  }
  return response.body;
}
