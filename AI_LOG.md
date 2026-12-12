# AI_LOG

Each significant use of an AI tool, with what I asked, what it produced, what
was wrong or missing, and what I changed.

---

## Entry 1 - Project structure and models

**What I asked:** a folder structure that satisfies PS-01, and a `Country`
model for REST Countries v5 with a defensive `fromJson`.

**What the AI produced:** the `models/`, `services/`, `providers/`,
`screens/`, `widgets/` folders, `Country.fromJson`, `Trip`, `Weather` and
`CurrencyRate`.

**What was wrong or missing:**
- The first `fromJson` would throw when `capitals` was an empty list. Some
  countries have no capital in the data. I kept the helper that returns an
  empty string instead.
- It first put the HTTP call in the widget. That breaks PS-03. I moved every
  request into `services/`.

**What I changed:** added the empty-capital case, moved all HTTP code to the
services, and kept the API field names in one place.

---

## Entry 2 - REST Countries v5 call

**What I asked:** a service that loads all ~250 countries.

**What the AI produced:** one request with `limit=100`, then a loop over
`offset` 0, 100 and 200 using `data.meta.more`.

**What was wrong or missing:**
- The first version used `restcountries.com/v3.1`, the old API that the brief
  says is shut down. I replaced it with `api.restcountries.com/countries/v5`.
- It sent the key as a query parameter. The brief asks for the
  `Authorization: Bearer` header. I changed the header.
- It had no guard against a double load. Two hot restarts started two loads
  and used 6 requests of the 1000 per month. I added the `_isLoading` guard
  and loaded once in the provider.

**What I changed:** v5 URL, Bearer header, one load, request only the needed
fields with `response_fields`.

---

## Entry 3 - Error handling

**What I asked:** error handling for no internet, API down, empty result, bad
key and quota, plus a Retry button.

**What the AI produced:** `ApiException` with `canRetry`, and a status-code
switch.

**What was wrong or missing:**
- Its first version offered Retry for every error, including 401 and 429. That
  is wrong: a retry cannot fix a bad key and it burns the quota.
- It also retried a 400 automatically. The brief says more than 15% failed 4xx
  requests disables the account.

**What I changed:** Retry is shown only for 5xx and network errors. 400-499
shows the message with no button.

---

## Entry 4 - Provider and favorites

**What I asked:** a provider for the list, the search text, the filter, the
sort and the favorites, with `shared_preferences`.

**What the AI produced:** `CountryProvider` with `visible({Country? home})`
and `toggleFavorite`.

**What was wrong or missing:**
- Favorites were loaded inside the screen. On a cold start, My Trips showed
  "No favorites" for a moment. I moved the load before `runApp` in `main.dart`.

**What I changed:** `SharedPreferences.getInstance()` is awaited before
`runApp`, and the providers get `prefs` from the constructor.

---

## Entry 5 - Personal twist: "How far is it?"

**What I asked:** distance from a home country, using the coordinates already
in the country data.

**What the AI produced:** the haversine function in `utils/distance.dart`, a
home-country provider, a setting in the Explore app bar, the distance card on
Detail and the "Distance from home" sort.

**What was wrong or missing:**
- The first sort crashed when a country had no coordinates. Now missing
  coordinates put the country at the end of the list.
- The distance was shown even when the home country was the same country.
  I added the "This is your home country" case.

**What I changed:** null checks, the same-country case, and a test for the
distance formula.

---

## Entry 6 - Flutter 3.50 problems found on the real machine

**What the AI produced:** the first working app.

**What was wrong or missing:**
- `flutter test` failed with
  "An Application Control policy blocked this file" on
  `dartaotruntime.exe`. The cause was Windows Smart App Control and the native
  build hook of `shared_preferences_foundation` 2.6.x. I pinned 2.5.6 in
  `dependency_overrides`. The app code did not change.
- `flutter build web` failed on `font-subset.exe`, blocked by the same policy.
  `--no-tree-shake-icons` avoids it.
- `flutter analyze` reports that `package:flutter/material.dart` is deprecated
  in favour of `material_ui`. This also appears in the Flutter 3.50 template.
  I kept `material.dart`, because every course example uses it.

**What I changed:** `pubspec.yaml`, the build command, and this note.

---

## Entry 7 - A blank Trips tab found in the browser

**What I asked:** a check of the screens in a browser, with screenshots.

**What the AI produced:** a working app in the widget tests, but in the browser
the Trips tab showed a grey area with nothing in it.

**What was wrong or missing:** two real bugs.
- `TripProvider.load()` called `prefs.getString()` outside its `try` block. A
  saved value of the wrong type made the whole provider throw, and the whole
  tab died. In a release build Flutter shows a grey box instead of the error,
  so it looked like a drawing problem. I moved the read inside the `try` and
did the same in `SettingsProvider`.
- The date row of a trip card had no `Expanded`, so it overflowed on a phone
  width. I wrapped the text.

I also replaced the `TabBar` + `TabBarView` of My Trips with a
`SegmentedButton`. Fewer moving parts, one screen, and it is easier to explain
and to change live.

**What I changed:** `trip_provider.dart`, `settings_provider.dart`,
`my_trips_screen.dart`, and two new widget tests (one for the normal case, one
for a broken saved value).

---

## Entry 8 - Review before the defense

**What I asked:** a review of the whole app against the brief, and questions a
teacher could ask.

**What the AI produced:** a checklist and a list of questions.

**What was wrong or missing:** nothing to fix in the code, but the review
reminded me that the free plan allows 1000 requests per month and that a full
load costs 3. I wrote down the request cost in the README.

**What I changed:** the README section on the API.
