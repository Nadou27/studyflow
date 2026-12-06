import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/task.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/priority_badge.dart';
import 'task_actions.dart';
import 'task_details_screen.dart';

class PlannerTaskTile extends StatelessWidget {
  const PlannerTaskTile({super.key, required this.task, this.swipe = false});
  final Task task;
  final bool swipe;
  Future<void> _menu(BuildContext context) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Edit task'),
              onTap: () => Navigator.pop(sheet, 'edit'),
            ),
            ListTile(
              leading: const Icon(Icons.share_outlined),
              title: const Text('Share task'),
              onTap: () => Navigator.pop(sheet, 'share'),
            ),
            ListTile(
              leading: const Icon(
                Icons.delete_outline,
                color: AppColors.highText,
              ),
              title: const Text('Delete task'),
              onTap: () => Navigator.pop(sheet, 'delete'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    if (choice == 'edit') {
      await openTaskForm(context, task: task);
    } else if (choice == 'share') {
      await shareTask(context, task);
    } else if (choice == 'delete') {
      final confirmed = await confirmTaskDelete(context, task);
      if (confirmed && context.mounted) {
        await deleteTask(context, task);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final subject = context.watch<AppState>().subjectById(task.subjectId);
    final color = Color(subject?.colorValue ?? 0xFF6554BD);
    final icon = switch (task.type) {
      TaskType.exam => Icons.school_outlined,
      TaskType.revision => Icons.menu_book_outlined,
      TaskType.project => Icons.code,
      TaskType.assignment => Icons.assignment_outlined,
      TaskType.other => Icons.event_note_outlined,
    };
    final card = Card(
      color: AppColors.surface,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.push<void>(
          context,
          MaterialPageRoute(builder: (_) => TaskDetailsScreen(task: task)),
        ),
        onLongPress: () => _menu(context),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    Text(
                      subject?.name ?? 'Unknown subject',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        PriorityBadge(priority: task.priority),
                        Text(
                          taskDate(task.dueDate),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Checkbox(
                value: task.isCompleted,
                onChanged: (v) {
                  if (v != null) {
                    toggleTask(context, task, v);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
    if (!swipe) {
      return card;
    }
    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: AppColors.highBackground,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline, color: AppColors.highText),
      ),
      confirmDismiss: (_) async {
        final confirmed = await confirmTaskDelete(context, task);
        if (confirmed && context.mounted) {
          await deleteTask(context, task);
        }
        return false;
      },
      child: card,
    );
  }
}
