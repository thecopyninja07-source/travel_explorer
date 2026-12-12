import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_explorer/providers/country_provider.dart';
import 'package:travel_explorer/providers/settings_provider.dart';
import 'package:travel_explorer/providers/trip_provider.dart';
import 'package:travel_explorer/screens/my_trips_screen.dart';

void main() {
  testWidgets('the Trips tab shows the planned trip', (tester) async {
    SharedPreferences.setMockInitialValues({
      'trips':
          '[{"id":"1","countryAlpha2":"fr","countryName":"France",'
              '"flagUrl":"","startDate":"2027-01-10T00:00:00.000",'
              '"endDate":"2027-01-17T00:00:00.000","notes":"Louvre"}]',
    });

    await tester.binding.setSurfaceSize(const Size(430, 932));
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)..load()),
          ChangeNotifierProvider(create: (_) => TripProvider(prefs)..load()),
          ChangeNotifierProvider(create: (_) => CountryProvider(prefs)),
        ],
        child: const MaterialApp(home: MyTripsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Trips'));
    await tester.pumpAndSettle();

    expect(find.text('France'), findsOneWidget);
    expect(find.text('Plan a new trip'), findsOneWidget);

    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('a broken saved value does not break the screen', (tester) async {
    // A value of the wrong type: the app must ignore it, not crash.
    SharedPreferences.setMockInitialValues({
      'trips': <String>['not', 'json'],
      'home_country': 42,
      'favorite_countries': 7,
    });

    await tester.binding.setSurfaceSize(const Size(430, 932));
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)..load()),
          ChangeNotifierProvider(create: (_) => TripProvider(prefs)..load()),
          ChangeNotifierProvider(create: (_) => CountryProvider(prefs)),
        ],
        child: const MaterialApp(home: MyTripsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Trips'));
    await tester.pumpAndSettle();

    expect(find.text('No trip planned'), findsOneWidget);

    await tester.binding.setSurfaceSize(null);
  });
}
