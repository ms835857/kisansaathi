import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/language.dart';
import '../../core/services.dart';
import '../offline/offline_banner.dart';
import 'weather_api.dart';
import 'weather_cache.dart';
import 'weather_cards.dart';
import 'weather_config.dart';
import 'weather_location.dart';
import 'weather_rules.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  WeatherLocation? _location;
  WeatherForecast? _forecast;
  DateTime? _cachedAt;
  bool _isLoading = true;
  bool _demoMode = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _loadWeather();
  }

  Future<void> _loadWeather() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
      _cachedAt = null;
    });

    if (_demoMode) {
      final rawDemo = await rootBundle.loadString(sampleStormAssetPath);
      final forecast = parseWeatherJsonString(rawDemo);
      if (!mounted) return;
      setState(() {
        _forecast = forecast;
        _isLoading = false;
      });
      await _notifyIfAlert(forecast);
      return;
    }

    final location = await getWeatherLocation();
    if (!mounted) return;
    setState(() => _location = location);

    try {
      final rawJson = await fetchWeatherRawJson(
        location.latitude,
        location.longitude,
      );
      await saveWeatherCache(rawJson);
      final forecast = parseWeatherJsonString(rawJson);
      if (!mounted) return;
      setState(() {
        _forecast = forecast;
        _isLoading = false;
      });
      await _notifyIfAlert(forecast);
    } catch (_) {
      final cached = loadWeatherCache();
      if (!mounted) return;
      setState(() {
        _forecast = cached?.forecast;
        _cachedAt = cached?.savedAt;
        _hasError = cached == null;
        _isLoading = false;
      });
    }
  }

  Future<void> _notifyIfAlert(WeatherForecast forecast) async {
    final advices = evaluateWeatherRules(forecast);
    if (advices.isEmpty || !mounted) return;
    // Read LanguageState directly instead of tr() because we are outside build().
    final isUrdu = context.read<LanguageState>().isUrdu;
    final title = isUrdu ? advices.first.titleUr : advices.first.titleEn;
    final body = advices.map((a) => isUrdu ? a.messageUr : a.messageEn).join('. ');
    await Services.notifications.showNow(weatherAlertNotificationId, title, body);
  }

  String _formatTime(DateTime dt) {
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-'
        '${dt.day.toString().padLeft(2, '0')} $hh:$mm';
  }

  String _locationMessage(BuildContext context, WeatherLocation location) {
    switch (location.status) {
      case LocationStatus.current:
        return tr(context, 'Using your current location.', 'آپ کا موجودہ مقام استعمال ہو رہا ہے۔');
      case LocationStatus.permissionDenied:
        return tr(
          context,
          'Location permission is denied. Showing weather for $defaultLocationNameEn.',
          'مقام کی اجازت نہیں دی گئی۔ $defaultLocationNameUr کا موسم دکھایا جا رہا ہے۔',
        );
      case LocationStatus.serviceOff:
        return tr(
          context,
          'Location is off. Showing weather for $defaultLocationNameEn.',
          'مقام کی سروس بند ہے۔ $defaultLocationNameUr کا موسم دکھایا جا رہا ہے۔',
        );
      case LocationStatus.failed:
        return tr(
          context,
          'Could not get your location. Showing weather for $defaultLocationNameEn.',
          'آپ کا مقام حاصل نہیں ہو سکا۔ $defaultLocationNameUr کا موسم دکھایا جا رہا ہے۔',
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final forecast = _forecast;
    final advices = forecast == null ? const <WeatherAdvice>[] : evaluateWeatherRules(forecast);

    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'Weather', 'موسم'))),
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SwitchListTile(
                  title: Text(tr(context, 'Demo mode', 'ڈیمو موڈ')),
                  subtitle: _demoMode
                      ? Text(tr(context, 'Sample data', 'نمونہ ڈیٹا'))
                      : null,
                  value: _demoMode,
                  onChanged: (value) {
                    setState(() => _demoMode = value);
                    _loadWeather();
                  },
                ),
                if (!_demoMode && _location != null)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(_locationMessage(context, _location!)),
                    ),
                  ),
                if (_cachedAt != null)
                  Card(
                    color: Colors.amber.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        '${tr(context, 'Last updated', 'آخری اپڈیٹ')}: ${_formatTime(_cachedAt!)}',
                      ),
                    ),
                  ),
                if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_hasError)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text(tr(
                            context,
                            'Could not load weather. Check your internet.',
                            'موسم لوڈ نہیں ہو سکا۔ اپنا انٹرنیٹ چیک کریں۔',
                          )),
                          const SizedBox(height: 8),
                          ElevatedButton(
                            onPressed: _loadWeather,
                            child: Text(tr(context, 'Try again', 'دوبارہ کوشش کریں')),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (forecast != null) ...[
                  CurrentWeatherCard(forecast: forecast),
                  const SizedBox(height: 12),
                  WeatherAdviceList(advices: advices),
                  const SizedBox(height: 12),
                  ForecastDayList(days: forecast.days),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
