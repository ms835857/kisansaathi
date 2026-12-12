// Fallback location, used when the phone cannot give a location.
// It lives here so the default is changed in one place only.
const double defaultLatitude = 33.68;
const double defaultLongitude = 73.05;
const String defaultLocationNameEn = 'Islamabad';
const String defaultLocationNameUr = 'اسلام آباد';

// Open-Meteo API settings live here so URL or timeout changes happen in one place.
const String openMeteoHost = 'api.open-meteo.com';
const String openMeteoPath = '/v1/forecast';
const Duration weatherRequestTimeout = Duration(seconds: 10);
const int forecastDays = 7;

// Farming alert thresholds live here so they are easy to tune without touching logic.
const int rainChanceThreshold = 60;
const double frostTempThresholdC = 3.0;
const double heatTempThresholdC = 40.0;
const double windSpeedThresholdKmh = 30.0;

// Storage, demo asset, and notification IDs for the weather module.
const String weatherBoxName = 'weather';
const String sampleStormAssetPath = 'assets/weather/sample_storm.json';
const int weatherAlertNotificationId = 10001;
