# Travel Explorer

A Flutter app to explore countries, see live destination information, and plan
trips.

**Course:** Polytech INTL 2026/2027 - Licence Informatique 3 - Atelier Flutter
(individual project, contrôle continu).

**Personal twist:** *How far is it?* - the student sets a home country once,
and every country then shows the distance in km from home. Explore can sort by
distance, and the Detail screen shows the distance.

---

## Repository map

```
lib/, test/, android/, web/   the app
README.md, AI_LOG.md          the documents to hand in
env.example.json              template for your API key
docs/screenshots/             the screenshots above
course_material/              the teacher's PDFs and slides (not part of the app)
```

`env.json` (your key) and `course_material/` are in `.gitignore`, so they are
never pushed to GitHub.

## Screenshots

| Explore | Country detail | Favorites | Trips |
| --- | --- | --- | --- |
| ![Explore](docs/screenshots/explore.png) | ![Detail](docs/screenshots/detail.png) | ![Favorites](docs/screenshots/favorites.png) | ![Trips](docs/screenshots/trips.png) |

On the Android emulator (Medium Phone, API 37), with the real API:

![On Android](docs/screenshots/android.png)

---

## APIs used

| API | What it gives | Key | Where in the code |
| --- | --- | --- | --- |
| [REST Countries v5](https://restcountries.com) | Name, flag, capital, region, population, currency, coordinates, area | **Yes**, free account | `lib/services/country_service.dart` |
| [Open-Meteo](https://open-meteo.com) | Current weather from latitude/longitude | No | `lib/services/weather_service.dart` |
| [Frankfurter](https://frankfurter.dev) | Exchange rate from the country currency | No | `lib/services/currency_service.dart` |

REST Countries is the main source. The app loads all countries in 3 pages
(100 per request) and asks for only the fields it uses with `response_fields`.

**Second API, chained from a country:** the Detail screen calls Open-Meteo with
the country's coordinates, and Frankfurter with the country's currency code.

Frankfurter covers about 30 currencies, and TND is not one of them. The app
shows a clear message for unsupported currencies instead of crashing.

---

## Target platform

This is an **Android mobile app**. The phone is the target: the layout is made
for a phone screen, and the data is saved on the device.

The `web/` folder is only a second target. It is useful to test the app in a
browser without a phone. The Android build is the one to hand in.

### Open it in Android Studio

1. Start Android Studio, then **Open** and choose this project folder.
2. Wait for the Gradle sync to finish (`flutter pub get` also runs).
3. Pick an emulator or a USB phone in the device list.
4. Add your key. Android Studio does not pass `env.json` by default, so either:
   - run from the terminal: `flutter run --dart-define-from-file=env.json`, or
   - open the run configuration and put
     `--dart-define-from-file=env.json` in **Additional run args**.

   Note: the path in the run args is relative to the project root.

## How to run

### 1. Get a free REST Countries key

1. Create a free account on <https://restcountries.com>.
2. Open the API Keys page and create a key.
3. Copy the key.

### 2. Put the key in `env.json` (never in Git)

Create a file `env.json` in the project root:

```json
{
  "RC_API_KEY": "your_key_here"
}
```

`env.json` is in `.gitignore`. `env.example.json` is the committed template.

### 3. Install and run

```bash
flutter pub get
flutter run --dart-define-from-file=env.json
```

You can also pass the key directly:

```bash
flutter run --dart-define=RC_API_KEY=your_key
```

The key is read in `lib/services/country_service.dart` with
`String.fromEnvironment('RC_API_KEY')`. It is never written in the code.

**Running in Chrome:** open the API Keys page on restcountries.com and add
`http://localhost` to the allowed origins of your key. If you do not, the
browser blocks the request.

### Test without using your quota

The free plan allows 1,000 requests per month and a full load costs 3. To work
on the UI without spending them, the base URL can be changed at build time:

```bash
flutter run --dart-define=RC_API_KEY=test \
  --dart-define=RC_BASE_URL=http://127.0.0.1:8089/countries/v5
```

Point it at any small server that returns the same JSON shape. The default is
the real REST Countries URL.

**Platform note (Windows only):** this machine has Windows Smart App Control
turned on. It blocks an Apple-only build helper of `shared_preferences_foundation`
2.6.x, so `pubspec.yaml` pins version 2.5.6 in `dependency_overrides`. The
`shared_preferences` API used by the app is the same. On a Mac, remove the
override and run `flutter pub get`.

If `flutter build web` fails on `font-subset.exe`, add
`--no-tree-shake-icons` (same cause: Smart App Control).

---

## Features

### Explore

- Grid of countries: flag, name and capital in a reusable `CountryCard`.
- Search by country name or capital, filters as you type.
- Filter by region, sort by name, population or **distance from home**.
- Pull to refresh.
- Favorite button on every card.

### Country detail

- Flag (Hero animation from the grid), region, capital, population, area,
  currency and coordinates.
- **Distance from home** (personal twist).
- Current weather from Open-Meteo, with its own loading, error and Retry state.
- Currency converter from the country currency, with an amount field and a
  target currency picker.

### My Trips

- **Favorites** tab: all favorite countries, with distance from home.
- **Trips** tab: plan a trip with a destination, a date range and notes. Edit
  and delete a trip. A countdown shows the days left.
- Favorites and trips are saved with `shared_preferences` and survive a restart.

---

## Project structure

```
lib/
  main.dart                 App entry, providers registered at the top
  theme.dart                Material 3 theme, one seed color
  models/                   Country, Trip, Weather, CurrencyRate
    country.dart            Country.fromJson for REST Countries v5
    trip.dart               A planned trip, toJson / fromJson
    weather.dart            Weather.fromJson + WMO code to text
    currency_rate.dart      CurrencyRate.fromJson
  services/                 All HTTP code, no API call in a widget
    api_exception.dart      One error type: message + canRetry
    country_service.dart    Paginated load, Bearer key, status code messages
    weather_service.dart    Open-Meteo current weather
    currency_service.dart   Frankfurter supported list + rate
  providers/                Shared state
    country_provider.dart   List, search, region, sort, favorites
    settings_provider.dart  Home country (personal twist)
    trip_provider.dart      Trips + save to shared_preferences
  screens/
    home_shell.dart         Bottom navigation: Explore, My Trips
    explore_screen.dart     Grid, search, filter, sort, pull to refresh
    detail_screen.dart      Country info, distance, weather, currency
    my_trips_screen.dart    Favorites and trips
  widgets/                  Reusable widgets
    country_card.dart       Flag, name, capital, distance, favorite
    flag_image.dart         Image with placeholder + Hero
    weather_panel.dart      Weather card with loading, error, Retry
    currency_panel.dart     Converter card with loading, error, Retry
    error_view.dart         Error message + Retry button
    loading_view.dart       Loading spinner
    home_country_dialog.dart Searchable country picker
    trip_form_dialog.dart   Trip form: destination, dates, notes
  utils/
    distance.dart           Haversine formula (distance in km)
    format.dart             Number, km, date and countdown text
```

### State management (Provider)

Three providers are registered once in `main.dart`:

| Provider | State |
| --- | --- |
| `CountryProvider` | Country list, loading flag, error, search text, region, sort mode, favorite codes |
| `SettingsProvider` | Home country code |
| `TripProvider` | Planned trips |

A favorite toggled on Detail changes `CountryProvider`, so Explore, the Detail
button and My Trips all update at once. Widgets only read state with
`context.watch` and send actions with `context.read`.

### Errors

The services turn HTTP statuses into messages:

| Status | Message | Retry? |
| --- | --- | --- |
| 401 | API key problem | No |
| 429 | Monthly limit reached | No |
| 400-499 | Request refused | No |
| 500+ | Server problem | Yes |
| No network / timeout | Cannot reach the service | Yes |

The app never retries a 400 or a 401 automatically: more than 15% failed 4xx
requests disables the REST Countries account.

---

## Tests

```bash
flutter test
```

The tests check the distance formula (Tunis to Paris is about 1500 km), the
`Country.fromJson` mapping, and the case where API fields are missing.

---

## Notes

- The country list is loaded once, in the provider - never in `build()`.
- `flutter analyze` is clean except the `package:flutter/material.dart`
  deprecation notice of Flutter 3.50, which also appears in the official
  template.
- Flags come from `flags.restcountries.com`, which needs no key. On the web,
  some flag images can be blocked by CORS; the app then shows a grey
  placeholder with the country code instead of breaking. On Android the
  images load normally.
