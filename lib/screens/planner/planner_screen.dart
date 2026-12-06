import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/empty_state.dart';
import 'task_actions.dart';
import 'planner_task_tile.dart';

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key});
  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  DateTime _day = calendarDay(DateTime.now());
  bool _all = false;
  String? _subject;
  String _status = 'All statuses', _search = '';
  DateTime _offset(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);
  void _week(int n) => setState(() {
    _day = _offset(_day, n * 7);
    _all = false;
  });
  Future<void> _pick() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(_day.year - 20),
      lastDate: DateTime(_day.year + 20, 12, 31),
    );
    if (mounted && d != null) {
      setState(() {
        _day = d;
        _all = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final monday = _offset(_day, 1 - _day.weekday);
    final tasks =
        (_all ? state.tasks : state.tasksForDate(_day)).where((t) {
          final subject = state.subjectById(t.subjectId)?.name ?? '';
          return (_subject == null || t.subjectId == _subject) &&
              (_status == 'All statuses' ||
                  (_status == 'Completed' ? t.isCompleted : !t.isCompleted)) &&
              '${t.title} $subject ${t.description}'.toLowerCase().contains(
                _search.trim().toLowerCase(),
              );
        }).toList()..sort((a, b) {
          final date = a.dueDate.compareTo(b.dueDate);
          return date != 0
              ? date
              : b.priority.index.compareTo(a.priority.index);
        });
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: Scaffold(
          backgroundColor: AppColors.background,
          floatingActionButton: FloatingActionButton(
            heroTag: 'planner-add',
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            tooltip: 'Add task',
            onPressed: () =>
                openTaskForm(context, initialDate: _all ? null : _day),
            child: const Icon(Icons.add),
          ),
          body: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    const Text(
                      'Make every day count.',
                      style: TextStyle(color: AppColors.muted),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      onChanged: (v) => setState(() => _search = v),
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Search tasks...',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: TextButton(
                                  onPressed: _pick,
                                  child: Text(
                                    DateFormat('MMMM yyyy', 'en').format(_day),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Previous week',
                                onPressed: () => _week(-1),
                                icon: const Icon(Icons.chevron_left),
                              ),
                              IconButton(
                                tooltip: 'Next week',
                                onPressed: () => _week(1),
                                icon: const Icon(Icons.chevron_right),
                              ),
                            ],
                          ),
                          GestureDetector(
                            onHorizontalDragEnd: (d) {
                              final v = d.primaryVelocity ?? 0;
                              if (v.abs() > 100) _week(v < 0 ? 1 : -1);
                            },
                            child: Row(
                              children: List.generate(7, (i) {
                                final date = _offset(monday, i);
                                final active = !_all && date == _day;
                                return Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 2,
                                    ),
                                    child: InkWell(
                                      onTap: () => setState(() {
                                        _day = date;
                                        _all = false;
                                      }),
                                      borderRadius: BorderRadius.circular(10),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 10,
                                        ),
                                        decoration: BoxDecoration(
                                          color: active
                                              ? AppColors.primary
                                              : AppColors.background,
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: Column(
                                          children: [
                                            Text(
                                              DateFormat(
                                                'E',
                                                'en',
                                              ).format(date).substring(0, 1),
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: active
                                                    ? Colors.white
                                                    : AppColors.muted,
                                              ),
                                            ),
                                            const SizedBox(height: 5),
                                            Text(
                                              '${date.day}',
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: active
                                                    ? Colors.white
                                                    : AppColors.text,
                                              ),
                                            ),
                                            const SizedBox(height: 5),
                                            Container(
                                              width: 5,
                                              height: 5,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color:
                                                    state
                                                        .tasksForDate(date)
                                                        .isEmpty
                                                    ? Colors.transparent
                                                    : active
                                                    ? Colors.white
                                                    : AppColors.primary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Text('Selected day'),
                            selected: !_all,
                            onSelected: (_) => setState(() => _all = false),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ChoiceChip(
                            label: const Text('All tasks'),
                            selected: _all,
                            onSelected: (_) => setState(() => _all = true),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _subject ?? '',
                            isExpanded: true,
                            decoration: const InputDecoration(
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 10,
                              ),
                            ),
                            items: [
                              const DropdownMenuItem(
                                value: '',
                                child: Text('All subjects'),
                              ),
                              ...state.subjects.map(
                                (s) => DropdownMenuItem(
                                  value: s.id,
                                  child: Text(
                                    s.name,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ],
                            onChanged: (v) =>
                                setState(() => _subject = v == '' ? null : v),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _status,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 10,
                              ),
                            ),
                            items: ['All statuses', 'Pending', 'Completed']
                                .map(
                                  (s) => DropdownMenuItem(
                                    value: s,
                                    child: Text(s),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _status = v);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _all
                                ? 'All tasks'
                                : _day == calendarDay(DateTime.now())
                                ? "Today's tasks"
                                : DateFormat('EEEE, MMM d', 'en').format(_day),
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        Text(
                          '${tasks.length} tasks',
                          style: const TextStyle(color: AppColors.primary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ]),
                ),
              ),
              if (tasks.isEmpty)
                const SliverToBoxAdapter(
                  child: EmptyState(
                    icon: Icons.event_available_outlined,
                    title: 'No tasks found',
                    message: 'Add a task or change your filters.',
                  ),
                ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 90),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => PlannerTaskTile(
                      key: ValueKey(tasks[i].id),
                      task: tasks[i],
                      swipe: true,
                    ),
                    childCount: tasks.length,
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
