import 'package:flutter/material.dart';

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({super.key, required this.index, required this.onChanged});
  final int index;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) => NavigationBar(
    selectedIndex: index,
    onDestinationSelected: onChanged,
    destinations: const [
      NavigationDestination(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home),
        label: 'Home',
      ),
      NavigationDestination(
        icon: Icon(Icons.calendar_today_outlined),
        label: 'Planner',
      ),
      NavigationDestination(icon: Icon(Icons.timer_outlined), label: 'Focus'),
      NavigationDestination(icon: Icon(Icons.school_outlined), label: 'Grades'),
      NavigationDestination(
        icon: Icon(Icons.bar_chart_outlined),
        label: 'Insights',
      ),
    ],
  );
}
