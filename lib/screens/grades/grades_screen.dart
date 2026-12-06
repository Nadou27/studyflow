import 'package:flutter/material.dart';

import '../../widgets/empty_state.dart';

// Starter screen. Replace this body in the assigned feature branch.
class GradesScreen extends StatelessWidget {
  const GradesScreen({super.key});
  @override
  Widget build(BuildContext context) => const EmptyState(
    icon: Icons.school_outlined,
    title: 'Grades module',
    message: 'Ready for development.',
  );
}
