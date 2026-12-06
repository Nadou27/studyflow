import 'package:flutter/material.dart';

import '../../widgets/empty_state.dart';

// Starter screen. Replace this body in the assigned feature branch.
class FocusScreen extends StatelessWidget {
  const FocusScreen({super.key});
  @override
  Widget build(BuildContext context) => const EmptyState(
    icon: Icons.timer_outlined,
    title: 'Focus module',
    message: 'Ready for development.',
  );
}
