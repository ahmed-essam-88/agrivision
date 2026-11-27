import 'package:flutter/material.dart';
import '../core/i18n.dart';
import 'home.dart';
import 'doctor.dart';
import 'farms.dart';
import 'weather_screen.dart';
import 'more.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => ShellState();
}

class ShellState extends State<Shell> {
  int _i = 0;
  void go(int i) => setState(() => _i = i);

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(onGo: go),
      const DoctorScreen(),
      const FarmsScreen(),
      const WeatherScreen(),
      const MoreScreen(),
    ];
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: KeyedSubtree(key: ValueKey(_i), child: pages[_i]),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _i,
        onDestinationSelected: go,
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home), label: context.tr('الرئيسية', 'Home')),
          NavigationDestination(icon: const Icon(Icons.document_scanner_outlined), selectedIcon: const Icon(Icons.document_scanner), label: context.tr('طبيب النبات', 'Doctor')),
          NavigationDestination(icon: const Icon(Icons.landscape_outlined), selectedIcon: const Icon(Icons.landscape), label: context.tr('مزارعي', 'Farms')),
          NavigationDestination(icon: const Icon(Icons.wb_sunny_outlined), selectedIcon: const Icon(Icons.wb_sunny), label: context.tr('الطقس', 'Weather')),
          NavigationDestination(icon: const Icon(Icons.apps_outlined), selectedIcon: const Icon(Icons.apps), label: context.tr('المزيد', 'More')),
        ],
      ),
    );
  }
}
