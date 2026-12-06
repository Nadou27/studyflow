import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/task.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/priority_badge.dart';
import 'task_actions.dart';

class TaskDetailsScreen extends StatelessWidget {
  const TaskDetailsScreen({super.key, required this.task});
  final Task task;
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final current = state.taskById(task.id);
    return Scaffold(
      appBar: AppBar(title: const Text('Task Details')),
      body: current == null
          ? const Center(child: Text('This task has been deleted.'))
          : SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      _Panel(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.assignment_outlined,
                                  size: 34,
                                  color: AppColors.primary,
                                ),
                                const Spacer(),
                                Chip(
                                  label: Text(
                                    current.isCompleted
                                        ? 'Completed'
                                        : 'Pending',
                                  ),
                                  backgroundColor: current.isCompleted
                                      ? AppColors.lowBackground
                                      : AppColors.mediumBackground,
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              current.title,
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            Text(
                              state.subjectById(current.subjectId)?.name ??
                                  'Unknown subject',
                              style: const TextStyle(color: AppColors.muted),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                PriorityBadge(priority: current.priority),
                                Chip(label: Text(labelOf(current.type))),
                              ],
                            ),
                            const Divider(),
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(
                                Icons.calendar_today_outlined,
                                color: AppColors.primary,
                              ),
                              title: Text(taskDate(current.dueDate)),
                              subtitle: Text(dueLabel(current.dueDate)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      _Panel(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Description',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              current.description.isEmpty
                                  ? 'No description added.'
                                  : current.description,
                              style: const TextStyle(color: AppColors.muted),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      _Panel(
                        child: CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            current.isCompleted
                                ? 'Task completed'
                                : 'Mark as completed',
                          ),
                          subtitle: const Text('Update your daily progress'),
                          value: current.isCompleted,
                          onChanged: (v) {
                            if (v != null) toggleTask(context, current, v);
                          },
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: () => openTaskForm(context, task: current),
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Edit task'),
                      ),
                      const SizedBox(height: 12),
                      FilledButton.tonalIcon(
                        onPressed: () => shareTask(context, current),
                        icon: const Icon(Icons.share_outlined),
                        label: const Text('Share task'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.highText,
                          backgroundColor: AppColors.highBackground,
                          minimumSize: const Size(48, 52),
                        ),
                        onPressed: () async {
                          if (!await confirmTaskDelete(context, current) ||
                              !context.mounted) {
                            return;
                          }
                          if (await deleteTask(context, current) &&
                              context.mounted) {
                            Navigator.pop(context);
                          }
                        },
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Delete task'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
    ),
    child: child,
  );
}
