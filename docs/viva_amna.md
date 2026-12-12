# Amna Munawar — Viva Notes (KisanSaathi)

## 1. Weather Feature (`lib/features/weather/`)
- Uses `geolocator` to check location service and permission; if denied, off, or timed out, it falls back to Islamabad (`33.68, 73.05`) from `weather_config.dart` and tells the user on screen.
- Calls the free Open-Meteo API with `http.get` and a 10-second timeout, then decodes the JSON response using `jsonDecode` in `weather_api.dart`.
- Applies four plain `if` rules in `evaluateWeatherRules` (`weather_rules.dart`, no UI): tomorrow rain > 60%, frost < 3°C, heat > 40°C, and wind > 30 km/h.
- Saves the last successful raw JSON response and timestamp as a plain Map in Hive box `weather`; when offline or failed, loads the cached weather and shows `"Last updated: ..."`.
- Implements `WeatherService.today()` in `OpenMeteoWeatherService` and replaces the fake service inside `initWeather()`.
- Calls `Services.notifications.showNow(10001, ...)` when an alert rule triggers while fetching weather (this runs when the app fetches weather, not while closed).
- Includes a **Demo mode** switch that loads `assets/weather/sample_storm.json` labelled `"Sample data"` so alerts can be shown anytime.

## 2. Mandi Rates (`lib/features/mandi/`)
- Loads 30 days of sample rates for `wheat`, `tomato`, `potato`, and `corn` across `Islamabad`, `Lahore`, and `Multan` from `assets/mandi/rates.json` (unit: PKR per 40 kg).
- Clearly displays **"Sample data, not live rates"** because real AMIS Punjab integration would require an official live API or backend scraper.
- Shows crop and city dropdowns, latest price, an up/down arrow compared to the previous day, and a 7-day or 30-day `LineChart` using `fl_chart`.
- Accepts an optional `cropId` route argument so the Voice feature can open `/mandi` directly to a specific crop.

## 3. Expense & Profit Tracker (`lib/features/expense/`)
- Stores each expense as a plain Map (`field`, `category`, `amount`, `date`, `note`) inside Hive box `expenses`, plus harvest yield and sale rate so data survives closing the app.
- Field options come from `Services.fields.all()` via the shared `FieldService` contract.
- Rejects empty, zero, or negative inputs before saving, and supports deleting saved expenses.
- Keeps all math in `expense_calc.dart`: `totalExpense = sum(amounts)`, `revenue = yield * saleRate`, and `profit = revenue - totalExpense`.
- Shows a green card for profit or red card for loss, plus a `PieChart` by category and `BarChart` by month (skipping charts safely when the list is empty).

## 4. Offline Banner (`lib/features/offline/`)
- Exports `OfflineBanner` widget using `connectivity_plus` (`checkConnectivity` and `onConnectivityChanged`) to show `"Offline mode"` when no network interface is connected.
- Placed at the top of `WeatherScreen` and shared with Saad by widget name (`OfflineBanner`) for `HomeScreen`.
- `connectivity_plus` only checks whether Wi-Fi/mobile network is connected, not whether actual internet works, so weather HTTP calls still use `try/catch` and timeouts.
