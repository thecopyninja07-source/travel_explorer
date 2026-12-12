import 'package:flutter/material.dart';

import 'explore_screen.dart';
import 'my_trips_screen.dart';

/// The two main tabs of the app. The detail screen is opened on top of them.
///
/// Screens are kept alive with [IndexedStack], so the search text and the
/// scroll position are kept when the student changes tab.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [
          ExploreScreen(),
          MyTripsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.public_outlined),
            selectedIcon: Icon(Icons.public),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.card_travel_outlined),
            selectedIcon: Icon(Icons.card_travel),
            label: 'My Trips',
          ),
        ],
      ),
    );
  }
}
