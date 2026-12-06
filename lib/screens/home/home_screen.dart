import 'package:flutter/material.dart';

import '../../widgets/empty_state.dart';

// Starter screen. Replace this body in the assigned feature branch.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) => const EmptyState(
    icon: Icons.home_outlined,
    title: 'Home module',
    message: 'Ready for development.',
  );
}
