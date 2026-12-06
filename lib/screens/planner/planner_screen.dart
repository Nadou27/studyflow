import 'package:flutter/material.dart';

import '../../widgets/empty_state.dart';

// Starter screen. Replace this body in the assigned feature branch.
class PlannerScreen extends StatelessWidget {
  const PlannerScreen({super.key});
  @override
  Widget build(BuildContext context) => const EmptyState(
    icon: Icons.calendar_today_outlined,
    title: 'Planner module',
    message: 'Ready for development.',
  );
}
