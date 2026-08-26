import 'package:flutter/material.dart';

import '../screens/home/home_screen.dart';
import '../screens/more/more_screen.dart';
import '../screens/scan/scan_screen.dart';
import '../screens/workers/workers_screen.dart';
import '../screens/zones/zones_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  static const int scanTabIndex = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _tabBody(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.qr_code_scanner),
            selectedIcon: Icon(Icons.qr_code_scanner),
            label: 'Scan',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups),
            label: 'Workers',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: 'Zones',
          ),
          NavigationDestination(
            icon: Icon(Icons.more_horiz),
            selectedIcon: Icon(Icons.more_horiz),
            label: 'More',
          ),
        ],
      ),
    );
  }

  Widget _tabBody() {
    switch (_selectedIndex) {
      case 0:
        return HomeScreen(
          onScanWristband: () {
            setState(() => _selectedIndex = scanTabIndex);
          },
        );
      case 1:
        return ScanScreen(
          onBack: () {
            setState(() => _selectedIndex = 0);
          },
        );
      case 2:
        return const WorkersScreen();
      case 3:
        return const ZonesScreen();
      default:
        return const MoreScreen();
    }
  }
}
