import 'package:flutter/material.dart';

import '../../widgets/empty_state.dart';

// Starter screen. Replace this body in the assigned feature branch.
class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});
  @override
  Widget build(BuildContext context) => const EmptyState(
    icon: Icons.bar_chart_outlined,
    title: 'Insights module',
    message: 'Ready for development.',
  );
}
