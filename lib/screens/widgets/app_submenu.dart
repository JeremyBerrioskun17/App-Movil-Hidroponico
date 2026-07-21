import 'package:flutter/material.dart';

typedef DestinationCallback = void Function(int index);

class AppSubmenu extends StatelessWidget {
  final int selectedIndex;
  final DestinationCallback onDestinationSelected;
  final Color? accent;

  const AppSubmenu({super.key, required this.selectedIndex, required this.onDestinationSelected, this.accent});

  @override
  Widget build(BuildContext context) {
    final Color color = accent ?? Theme.of(context).colorScheme.primary;

    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
      destinations: [
        NavigationDestination(
          icon: const Icon(Icons.search_outlined),
          selectedIcon: Icon(Icons.search, color: color),
          label: 'Diagnostic'),
      NavigationDestination(
        icon: const Icon(Icons.dashboard_outlined),
        selectedIcon: Icon(Icons.dashboard, color: color),
        label: 'Dashboard'),
        NavigationDestination(
            icon: const Icon(Icons.agriculture_outlined),
            selectedIcon: Icon(Icons.agriculture, color: color),
            label: 'Cosechas'),
        NavigationDestination(
            icon: const Icon(Icons.tune),
            selectedIcon: Icon(Icons.tune, color: color),
            label: 'Control'),
        NavigationDestination(
            icon: const Icon(Icons.schedule_outlined),
            selectedIcon: Icon(Icons.schedule, color: color),
            label: 'Horarios'),
      NavigationDestination(
        icon: const Icon(Icons.table_chart_outlined),
        selectedIcon: Icon(Icons.table_chart, color: color),
        label: 'Registros'),
      ],
    );
  }
}
