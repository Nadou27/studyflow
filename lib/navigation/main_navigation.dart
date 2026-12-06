import 'package:flutter/material.dart';

import '../screens/home/home_screen.dart';
import '../screens/planner/planner_screen.dart';
import '../screens/focus/focus_screen.dart';
import '../screens/grades/grades_screen.dart';
import '../screens/insights/insights_screen.dart';
import '../widgets/bottom_nav_bar.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});
  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _index = 0;
  static const _titles = [
    'StudyFlow',
    'My Planner',
    'Focus Time',
    'My Grades',
    'Your Insights',
  ];
  void _select(int index) => setState(() => _index = index);
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_titles[_index])),
    body: SafeArea(
      child: IndexedStack(
        index: _index,
        children: [
          HomeScreen(
            onOpenPlanner: () => _select(1),
            onOpenFocus: () => _select(2),
          ),
          const PlannerScreen(),
          const FocusScreen(),
          const GradesScreen(),
          const InsightsScreen(),
        ],
      ),
    ),
    bottomNavigationBar: BottomNavBar(index: _index, onChanged: _select),
  );
}
