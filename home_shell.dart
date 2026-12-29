import 'package:flutter/material.dart';
import '../state/app_state.dart';
import 'dashboard_screen.dart';
import 'anatomy_studio_screen.dart';
import 'distance_screen.dart';
import 'nutrition_screen.dart';
import 'profile_screen.dart';

class HomeShell extends StatefulWidget {
  final AppState state;
  const HomeShell({super.key, required this.state});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(state: widget.state),
      AnatomyStudioScreen(state: widget.state),
      DistanceScreen(state: widget.state),
      NutritionScreen(state: widget.state),
      ProfileScreen(state: widget.state),
    ];

    return Scaffold(
      body: SafeArea(child: pages[_index]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        backgroundColor: const Color(0xFF0F172A),
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.accessibility_new_rounded), label: 'Studio'),
          NavigationDestination(icon: Icon(Icons.directions_run_rounded), label: 'Distance'),
          NavigationDestination(icon: Icon(Icons.restaurant_rounded), label: 'Foods'),
          NavigationDestination(icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }
}
