import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../models/task.dart';
import '../../state/app_state.dart';
import 'task_form_screen.dart';

String labelOf(Enum value) =>
    '${value.name[0].toUpperCase()}${value.name.substring(1)}';
String taskDate(DateTime date) => DateFormat('MMM d, yyyy', 'en').format(date);
DateTime calendarDay(DateTime d) => DateTime(d.year, d.month, d.day);
String dueLabel(DateTime date) {
  final today = calendarDay(DateTime.now());
  final days = DateTime.utc(
    date.year,
    date.month,
    date.day,
  ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
  if (days == 0) return 'Today';
  if (days == 1) return 'Tomorrow';
  if (days < 0) return '${-days} day${days == -1 ? '' : 's'} overdue';
  return 'In $days days';
}

void taskMessage(BuildContext context, String message) {
  if (context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

Future<void> openTaskForm(
  BuildContext context, {
  Task? task,
  DateTime? initialDate,
}) async {
  final result = await Navigator.of(context).push<Task>(
    MaterialPageRoute(
      builder: (_) => TaskFormScreen(task: task, initialDate: initialDate),
    ),
  );
  if (result != null && context.mounted) {
    taskMessage(context, task == null ? 'Task added.' : 'Task updated.');
  }
}

Future<void> toggleTask(BuildContext context, Task task, bool value) async {
  try {
    await context.read<AppState>().setTaskCompleted(task.id, value);
  } catch (e) {
    if (context.mounted) taskMessage(context, 'Unable to update task: $e');
  }
}

Future<bool> confirmTaskDelete(BuildContext context, Task task) async {
  return await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const Text('Delete this task?'),
          content: Text('“${task.title}” will be permanently removed.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Delete'),
            ),
          ],
        ),
      ) ??
      false;
}

Future<bool> deleteTask(BuildContext context, Task task) async {
  try {
    await context.read<AppState>().deleteTask(task.id);
    return true;
  } catch (e) {
    if (context.mounted) taskMessage(context, 'Unable to delete task: $e');
    return false;
  }
}

Future<void> shareTask(BuildContext context, Task task) async {
  final subject =
      context.read<AppState>().subjectById(task.subjectId)?.name ??
      'Unknown subject';
  final box = context.findRenderObject();
  final origin = box is RenderBox && box.hasSize
      ? box.localToGlobal(Offset.zero) & box.size
      : null;
  try {
    await SharePlus.instance.share(
      ShareParams(
        text:
            '${task.title}\nSubject: $subject\nDue: ${taskDate(task.dueDate)}\nPriority: ${labelOf(task.priority)}\nType: ${labelOf(task.type)}\n${task.description}',
        sharePositionOrigin: origin,
      ),
    );
  } catch (e) {
    if (context.mounted) {
      taskMessage(context, 'Sharing is unavailable on this device.');
    }
  }
}
