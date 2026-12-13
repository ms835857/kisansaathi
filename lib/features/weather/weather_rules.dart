import 'weather_api.dart';
import 'weather_config.dart';

class WeatherAdvice {
  final String titleEn;
  final String titleUr;
  final String messageEn;
  final String messageUr;

  const WeatherAdvice({
    required this.titleEn,
    required this.titleUr,
    required this.messageEn,
    required this.messageUr,
  });
}

// Pure rule function with no UI dependencies so it can be unit tested directly.
List<WeatherAdvice> evaluateWeatherRules(WeatherForecast forecast) {
  if (forecast.days.isEmpty) return const [];

  final today = forecast.days.first;
  // Rain rule checks tomorrow's rain chance because watering happens today.
  final tomorrowRain = forecast.days.length > 1
      ? forecast.days[1].rainChance
      : 0;
  final advices = <WeatherAdvice>[];

  if (tomorrowRain > rainChanceThreshold) {
    advices.add(
      const WeatherAdvice(
        titleEn: 'Rain Alert',
        titleUr: 'بارش کی تنبیہ',
        messageEn: 'Rain tomorrow, do not water today',
        messageUr: 'کل بارش کا امکان ہے، آج پانی نہ دیں',
      ),
    );
  }

  if (today.minTempC < frostTempThresholdC) {
    advices.add(
      const WeatherAdvice(
        titleEn: 'Frost Alert',
        titleUr: 'پالے کی تنبیہ',
        messageEn: 'Frost alert',
        messageUr: 'پالا پڑنے کا خطرہ ہے',
      ),
    );
  }

  if (today.maxTempC > heatTempThresholdC) {
    advices.add(
      const WeatherAdvice(
        titleEn: 'Heat Alert',
        titleUr: 'گرمی کی تنبیہ',
        messageEn: 'Water in morning or evening',
        messageUr: 'صبح یا شام کے وقت پانی دیں',
      ),
    );
  }

  if (today.maxWindKmh > windSpeedThresholdKmh ||
      forecast.currentWindKmh > windSpeedThresholdKmh) {
    advices.add(
      const WeatherAdvice(
        titleEn: 'Wind Alert',
        titleUr: 'تیز ہوا کی تنبیہ',
        messageEn: 'Do not spray',
        messageUr: 'اسپرے نہ کریں',
      ),
    );
  }

  return advices;
}
