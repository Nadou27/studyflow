import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../models/subject.dart';
import '../../models/task.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/primary_button.dart';
import 'task_actions.dart';

class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({super.key, this.task, this.initialDate});
  final Task? task;
  final DateTime? initialDate;
  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _key = GlobalKey<FormState>();
  late final TextEditingController _title, _description;
  String? _subject;
  DateTime? _date;
  late TaskType _type;
  late TaskPriority _priority;
  bool _saving = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    final t = widget.task;
    _title = TextEditingController(text: t?.title);
    _description = TextEditingController(text: t?.description);
    _subject = t?.subjectId;
    _date = t?.dueDate ?? widget.initialDate;
    _type = t?.type ?? TaskType.assignment;
    _priority = t?.priority ?? TaskPriority.medium;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initial = _date ?? now;
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(
        initial.year < now.year - 10 ? initial.year : now.year - 10,
      ),
      lastDate: DateTime(
        initial.year > now.year + 20 ? initial.year + 1 : now.year + 20,
        12,
        31,
      ),
    );
    if (mounted && date != null) setState(() => _date = date);
  }

  Future<void> _addSubject() async {
    // Quick entry only; the full subject screen remains Student 2's responsibility.
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _SubjectDialog(),
    );
    if (!mounted || name == null) return;
    final subject = Subject(id: const Uuid().v4(), name: name);
    try {
      await context.read<AppState>().addSubject(subject);
      if (mounted) {
        setState(() {
          _subject = subject.id;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = 'Unable to add subject: $e');
    }
  }

  Future<void> _save() async {
    if (_saving || !_key.currentState!.validate()) return;
    if (_date == null || _subject == null) {
      setState(() => _error = 'Select a subject and due date.');
      return;
    }
    final state = context.read<AppState>();
    final old = widget.task;
    final latest = old == null ? null : state.taskById(old.id);
    if (old != null && latest == null) {
      setState(() => _error = 'This task no longer exists.');
      return;
    }
    final task = Task(
      id: old?.id ?? const Uuid().v4(),
      subjectId: _subject!,
      title: _title.text.trim(),
      description: _description.text.trim(),
      dueDate: _date!,
      priority: _priority,
      type: _type,
      isCompleted: latest?.isCompleted ?? false,
    );
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await state.saveTask(task);
      if (mounted) Navigator.pop(context, task);
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Unable to save task: $e';
        });
      }
    }
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: 8),
    child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
  );
  @override
  Widget build(BuildContext context) {
    final subjects = context.watch<AppState>().subjects;
    final editing = widget.task != null;
    final selected = subjects.any((s) => s.id == _subject) ? _subject : null;
    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Edit task' : 'Add new task')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Form(
              key: _key,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Text(
                    'Plan your next achievement.',
                    style: TextStyle(color: AppColors.muted),
                  ),
                  _label('Task title *'),
                  TextFormField(
                    controller: _title,
                    enabled: !_saving,
                    decoration: const InputDecoration(
                      hintText: 'e.g. Flutter project',
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Please enter a task title.'
                        : null,
                  ),
                  _label('Subject *'),
                  DropdownButtonFormField<String>(
                    key: ValueKey(selected),
                    initialValue: selected,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      hintText: 'Select a subject',
                    ),
                    items: subjects
                        .map(
                          (s) => DropdownMenuItem(
                            value: s.id,
                            child: Text(
                              s.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: _saving
                        ? null
                        : (v) => setState(() => _subject = v),
                    validator: (v) =>
                        v == null ? 'Please select a subject.' : null,
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: _saving ? null : _addSubject,
                      icon: const Icon(Icons.add),
                      label: const Text('Add subject'),
                    ),
                  ),
                  _label('Due date *'),
                  Material(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    child: ListTile(
                      onTap: _saving ? null : _pickDate,
                      title: Text(
                        _date == null ? 'Select a date' : taskDate(_date!),
                      ),
                      trailing: const Icon(Icons.calendar_today_outlined),
                    ),
                  ),
                  _label('Task type'),
                  DropdownButtonFormField<TaskType>(
                    initialValue: _type,
                    isExpanded: true,
                    items: TaskType.values
                        .map(
                          (v) => DropdownMenuItem(
                            value: v,
                            child: Text(labelOf(v)),
                          ),
                        )
                        .toList(),
                    onChanged: _saving
                        ? null
                        : (v) {
                            if (v != null) setState(() => _type = v);
                          },
                  ),
                  _label('Priority'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: TaskPriority.values
                        .map(
                          (p) => ChoiceChip(
                            label: Text(labelOf(p)),
                            selected: _priority == p,
                            onSelected: _saving
                                ? null
                                : (_) => setState(() => _priority = p),
                            selectedColor: switch (p) {
                              TaskPriority.low => AppColors.lowBackground,
                              TaskPriority.medium => AppColors.mediumBackground,
                              TaskPriority.high => AppColors.highBackground,
                            },
                          ),
                        )
                        .toList(),
                  ),
                  _label('Description (optional)'),
                  TextFormField(
                    controller: _description,
                    enabled: !_saving,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Add instructions or notes...',
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '* Required fields',
                    style: TextStyle(color: AppColors.muted),
                  ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        _error!,
                        style: const TextStyle(color: AppColors.highText),
                      ),
                    ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: _saving
                        ? 'Saving...'
                        : editing
                        ? 'Save changes'
                        : 'Save task',
                    onPressed: _saving ? null : _save,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SubjectDialog extends StatefulWidget {
  const _SubjectDialog();
  @override
  State<_SubjectDialog> createState() => _SubjectDialogState();
}

class _SubjectDialogState extends State<_SubjectDialog> {
  final _controller = TextEditingController();
  final _form = GlobalKey<FormState>();
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Add subject'),
    content: Form(
      key: _form,
      child: TextFormField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(hintText: 'Subject name'),
        validator: (v) =>
            v == null || v.trim().isEmpty ? 'Enter a name.' : null,
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      TextButton(
        onPressed: () {
          if (_form.currentState!.validate()) {
            Navigator.pop(context, _controller.text.trim());
          }
        },
        child: const Text('Add'),
      ),
    ],
  );
}
