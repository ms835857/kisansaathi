# Amna Munawar: Weather, Mandi, Expenses, Offline (Windows)

Read `00_TEAM_GUIDE.md` first. Your folders: `lib/features/{weather,mandi,expense,offline}`, `assets/{weather,mandi}`, `docs/viva_amna.md`.

## Setup (once)

1. Install Git for Windows, Flutter (stable, **same version as the README**), Android Studio, and Antigravity or OpenCode from their official sites.
2. Add `flutter\bin` to PATH. Run `flutter doctor`, then `flutter doctor --android-licenses`.
3. Enable Developer Mode in Windows settings (Flutter plugins need it). Enable USB debugging on your phone; install your phone's USB driver if it is not detected.
4. Clone into a short path: `C:\dev\kisansaathi`. Then `flutter pub get` and `flutter run`.
5. Run `cd android` then `.\gradlew signingReport` and send Saad your SHA-1 and SHA-256.
6. `git checkout -b amna/weather`

Wait for Saad's skeleton before coding. Do not edit `pubspec.yaml`, `android/` or `lib/core`.

## Task 1: Weather (start here)

Use **Open-Meteo**: free for this use, no API key.

```
https://api.open-meteo.com/v1/forecast?latitude=33.68&longitude=73.05
&current=temperature_2m,wind_speed_10m
&daily=temperature_2m_max,temperature_2m_min,precipitation_probability_max,wind_speed_10m_max
&timezone=auto&forecast_days=7
```

(Join into one line. Open it in a browser first and read the JSON.)

Steps:
1. Get location with `geolocator`. Ask permission. If denied or off, use Islamabad from `weather_config.dart` and say so on screen.
2. `http.get` with a timeout, then `jsonDecode`.
3. Write a **separate function with no UI** that applies the rules:

| Rule | Check | Advice |
|---|---|---|
| Rain | tomorrow's rain chance > 60% | Rain tomorrow, do not water today |
| Frost | minimum temperature < 3°C | Frost alert |
| Heat | maximum temperature > 40°C | Water in morning or evening |
| Wind | wind > 30 km/h | Do not spray |

Put the numbers in `weather_config.dart`. Write advice in English and Urdu.

4. Screen: current temperature, advice cards, 7-day list.
5. Save the last good response and its time in Hive box `weather`. If the request fails, show that with "Last updated: ...".
6. Implement `WeatherService.today()` (`rainChance` = tomorrow's value) and replace the fake in `initWeather()`.
7. If there is an alert, call `Services.notifications.showNow(10001, ...)`. This fires when the app fetches weather, not while it is closed. Say that in the viva.
8. Add a "Demo mode" switch that loads `assets/weather/sample_storm.json`, so you can show alerts on a sunny day. Label it "Sample data".

**Done when:** it works online, in airplane mode, and with location denied. Write 3 small tests in `test/weather_rules_test.dart` and run `flutter test`.

## Task 2: Mandi rates

- `assets/mandi/rates.json`: wheat, tomato, potato, corn; cities Islamabad, Lahore, Multan; 30 days. Format: `{"crop","city","price","date"}`. State the unit (for example PKR per 40 kg).
- You may let AI write a small script that generates the data, starting from prices you check on AMIS Punjab (amis.pk).
- Screen: crop and city dropdowns, latest price, up/down arrow against the previous day, `LineChart` from `fl_chart` for 7 or 30 days.
- Show a visible label: **"Sample data, not live rates"**.
- Accept an optional `cropId` route argument (the voice feature uses it).

## Task 3: Expense and profit tracker

- Add form: field (from `Services.fields.all()`), category (seed, fertilizer, spray, labour, water, other), amount, date, note.
- Save as Maps in Hive box `expenses`. List with delete.
- Harvest income form: yield (maund) × sale rate.
- Calculations in a separate file:
  - `totalExpense` = sum of amounts
  - `revenue` = yield × rate
  - `profit` = revenue − totalExpense
- Card: green for profit, red for loss.
- `PieChart` by category, `BarChart` by month.
- Reject empty, zero or negative amounts. Handle the empty list (no chart errors).

**Done when:** data survives closing the app. Test one example by hand with a calculator.

## Task 4: Offline banner

A widget in `features/offline/` using `connectivity_plus` that shows "Offline mode". Give Saad the widget name so he can place it on Home. Add it to your weather screen.

Note: this package reports whether a network is connected, **not** whether the internet works. So still handle failed requests.

## AI prompts to start with

```
Read AGENTS.md, 00_TEAM_GUIDE.md and 02_AMNA.md. I am Amna.
Do only Task 1, step 1. Explain the plan simply, then wait for ok.
```

```
Explain this JSON response and exactly which lines of my code read each value.
```

## Viva questions to be able to answer

1. What is an API? What is JSON parsing?
2. What are `Future`, `async` and `await`? Why not block the screen?
3. How do you get location, and what if permission is denied?
4. How are the weather rules applied? Is it AI? (No, if-conditions.)
5. What works offline and what does not?
6. Why Hive instead of a server database?
7. How is profit calculated?
8. Are the mandi rates real? What would real integration need?
9. Why does your class `implement WeatherService`?
