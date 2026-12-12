import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/country_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/trip_provider.dart';
import 'screens/home_shell.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // The saved data is loaded before the first frame, so favorites and trips
  // are correct from the start with no empty flash.
  final prefs = await SharedPreferences.getInstance();

  runApp(
    MultiProvider(
      // All providers are registered here, at the top of the tree.
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)..load()),
        ChangeNotifierProvider(create: (_) => TripProvider(prefs)..load()),
        ChangeNotifierProvider(
          create: (_) => CountryProvider(prefs)..loadCountries(),
        ),
      ],
      child: const TravelExplorerApp(),
    ),
  );
}

class TravelExplorerApp extends StatelessWidget {
  const TravelExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Travel Explorer',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const HomeShell(),
    );
  }
}
