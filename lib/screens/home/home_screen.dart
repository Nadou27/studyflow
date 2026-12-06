import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../planner/planner_task_tile.dart';
import '../planner/task_actions.dart';
import '../planner/task_details_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.onOpenPlanner, this.onOpenFocus});
  final VoidCallback? onOpenPlanner, onOpenFocus;
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final tasks = state.todayTasks;
    final completed = tasks.where((t) => t.isCompleted).length;
    final percent = state.dailyCompletionPercentage;
    final minutes = state.todayStudyMinutes;
    final upcoming = state.upcomingTasks().take(4).toList();
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: Scaffold(
          backgroundColor: AppColors.background,
          floatingActionButton: FloatingActionButton(
            heroTag: 'home-add',
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            tooltip: 'Add task',
            onPressed: () => openTaskForm(context, initialDate: DateTime.now()),
            child: const Icon(Icons.add),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 90),
            children: [
              Row(
                children: [
                  Image.asset(
                    'assets/images/studyflow_logo.png',
                    width: 36,
                    height: 36,
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                  ),
                  const SizedBox(width: 9),
                  const Text(
                    'studyflow.',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  const CircleAvatar(
                    backgroundColor: AppColors.accent,
                    child: Icon(
                      Icons.school_outlined,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'Hello, Student!',
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 4),
              Text(
                DateFormat('EEEE, MMMM d', 'en').format(DateTime.now()),
                style: const TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Daily progress',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${percent.round()}%',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '$completed of ${tasks.length} tasks completed',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 74,
                          height: 74,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox.expand(
                                child: CircularProgressIndicator(
                                  value: percent / 100,
                                  strokeWidth: 7,
                                  backgroundColor: AppColors.secondary,
                                  color: Colors.white,
                                ),
                              ),
                              const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 30,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: percent / 100,
                        minHeight: 6,
                        color: Colors.white,
                        backgroundColor: AppColors.secondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      tasks.isEmpty
                          ? 'Add a task to get started!'
                          : completed == tasks.length
                          ? 'Great work! All tasks for today are complete.'
                          : 'Keep going, you’re making progress!',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Material(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(16),
                child: ListTile(
                  onTap: onOpenFocus,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: const Icon(
                    Icons.timer_outlined,
                    color: AppColors.primary,
                    size: 32,
                  ),
                  title: const Text(
                    'Study time today',
                    style: TextStyle(color: AppColors.primary, fontSize: 12),
                  ),
                  subtitle: Text(
                    '${minutes ~/ 60}h ${minutes % 60}m',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _Heading(title: "Today's tasks", action: onOpenPlanner),
              if (tasks.isEmpty)
                const _EmptyMessage(
                  message: 'No tasks for today. Add one to get started.',
                ),
              ...tasks.map(
                (task) => PlannerTaskTile(key: ValueKey(task.id), task: task),
              ),
              const SizedBox(height: 16),
              _Heading(title: 'Upcoming deadlines', action: onOpenPlanner),
              if (upcoming.isEmpty)
                const _EmptyMessage(message: 'No upcoming deadlines.'),
              ...upcoming.map(
                (task) => Card(
                  color: AppColors.surface,
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListTile(
                    onTap: () => Navigator.push<void>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TaskDetailsScreen(task: task),
                      ),
                    ),
                    leading: Container(
                      width: 48,
                      height: 54,
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            DateFormat(
                              'MMM',
                              'en',
                            ).format(task.dueDate).toUpperCase(),
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 10,
                            ),
                          ),
                          Text(
                            '${task.dueDate.day}',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    title: Text(
                      task.title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${state.subjectById(task.subjectId)?.name ?? 'Unknown subject'} · ${dueLabel(task.dueDate)}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.title, this.action});
  final String title;
  final VoidCallback? action;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(title, style: Theme.of(context).textTheme.titleLarge),
      ),
      if (action != null)
        TextButton(onPressed: action, child: const Text('View all')),
    ],
  );
}

class _EmptyMessage extends StatelessWidget {
  const _EmptyMessage({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    margin: const EdgeInsets.only(top: 8),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Text(message, style: const TextStyle(color: AppColors.muted)),
  );
}
