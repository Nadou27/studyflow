import 'package:flutter/material.dart';

import '../models/task.dart';
import '../theme/app_colors.dart';

class PriorityBadge extends StatelessWidget {
  const PriorityBadge({super.key, required this.priority});
  final TaskPriority priority;
  @override
  Widget build(BuildContext context) {
    final (label, background, foreground) = switch (priority) {
      TaskPriority.low => ('Low', AppColors.lowBackground, AppColors.lowText),
      TaskPriority.medium => (
        'Medium',
        AppColors.mediumBackground,
        AppColors.mediumText,
      ),
      TaskPriority.high => (
        'High',
        AppColors.highBackground,
        AppColors.highText,
      ),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          label,
          style: TextStyle(
            color: foreground,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
