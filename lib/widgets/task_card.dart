import 'package:flutter/material.dart';

import '../models/task.dart';
import '../theme/app_colors.dart';
import 'priority_badge.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.subjectName,
    this.onTap,
    this.onChanged,
    this.onLongPress,
  });
  final Task task;
  final String subjectName;
  final VoidCallback? onTap, onLongPress;
  final ValueChanged<bool>? onChanged;
  @override
  Widget build(BuildContext context) => Card(
    color: AppColors.surface,
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: ListTile(
      onTap: onTap,
      onLongPress: onLongPress,
      leading: const Icon(Icons.assignment_outlined, color: AppColors.primary),
      title: Text(
        task.title,
        style: TextStyle(
          decoration: task.isCompleted ? TextDecoration.lineThrough : null,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(subjectName),
          const SizedBox(height: 4),
          PriorityBadge(priority: task.priority),
        ],
      ),
      trailing: Checkbox(
        value: task.isCompleted,
        onChanged: onChanged == null
            ? null
            : (value) {
                if (value != null) onChanged!(value);
              },
      ),
    ),
  );
}
