
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../models/grade.dart';
import '../../models/subject.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';

class GradesScreen extends StatefulWidget {
  const GradesScreen({super.key});

  @override
  State<GradesScreen> createState() => _GradesScreenState();
}

class _GradesScreenState extends State<GradesScreen> {
  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openGradeDialog(Subject subject, {Grade? grade}) async {
    // Get dependencies before opening the dialog.
    final appState = context.read<AppState>();
    final messenger = ScaffoldMessenger.of(context);

    final formKey = GlobalKey<FormState>();

    final titleController =
        TextEditingController(text: grade?.title ?? '');

    final scoreController =
        TextEditingController(text: grade?.score.toString() ?? '');

    final coefficientController =
        TextEditingController(
      text: grade?.coefficient.toString() ?? '1',
    );

    Grade? result;

    try {
      final route = DialogRoute<Grade>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: Text(grade == null ? 'Add Grade' : 'Edit Grade'),
            content: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Subject: ${subject.name}',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Grade title',
                        hintText: 'Example: Exam, Quiz...',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter a grade title';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    TextFormField(
                      controller: scoreController,
                      keyboardType:
                          const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Score / 20',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        final score =
                            double.tryParse(value?.trim() ?? '');

                        if (score == null ||
                            !score.isFinite ||
                            score < 0 ||
                            score > 20) {
                          return 'Enter a score between 0 and 20';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    TextFormField(
                      controller: coefficientController,
                      keyboardType:
                          const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Coefficient',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        final coefficient =
                            double.tryParse(value?.trim() ?? '');

                        if (coefficient == null ||
                            !coefficient.isFinite ||
                            coefficient <= 0) {
                          return 'Coefficient must be positive';
                        }

                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  if (!formKey.currentState!.validate()) return;

                  Navigator.pop(
                    dialogContext,
                    Grade(
                      id: grade?.id ?? const Uuid().v4(),
                      subjectId: subject.id,
                      title: titleController.text.trim(),
                      score: double.parse(scoreController.text.trim()),
                      coefficient: double.parse(
                        coefficientController.text.trim(),
                      ),
                    ),
                  );
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      );

      result = await Navigator.of(
        context,
        rootNavigator: true,
      ).push<Grade>(route);

      await route.completed;

    } finally {
      titleController.dispose();
      scoreController.dispose();
      coefficientController.dispose();
    }

    if (result == null || !mounted) return;

    try {
      // Save the grade.
      await appState.saveGrade(result);

      if (!mounted) return;

      // Show success without looking up inherited dependencies again.
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            grade == null
                ? 'Grade added successfully!'
                : 'Grade updated successfully!',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      messenger.showSnackBar(
        SnackBar(content: Text('Could not save grade: $e')),
      );
    }
  }

  Future<void> _deleteGrade(Grade grade) async {
    final appState = context.read<AppState>();
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Grade'),
        content: Text(
          'Are you sure you want to delete "${grade.title}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await appState.deleteGrade(grade.id);

      if (!mounted) return;

      messenger.showSnackBar(
        const SnackBar(content: Text('Grade deleted successfully!')),
      );
    } catch (e) {
      if (!mounted) return;

      messenger.showSnackBar(
        SnackBar(content: Text('Could not delete grade: $e')),
      );
    }
  }

  Widget _buildAverageCard(double? average) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Overall Weighted Average',
            style: TextStyle(color: Colors.white70, fontSize: 15),
          ),
          const SizedBox(height: 12),
          Text(
            average == null ? '-- / 20' : '${average.toStringAsFixed(2)} / 20',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Your academic performance',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectCard(
    Subject subject,
    List<Grade> grades,
    double? average,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  subject.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                ),
              ),
              Text(
                average == null
                    ? '-- / 20'
                    : '${average.toStringAsFixed(2)} / 20',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),

          const Divider(height: 24),

          if (grades.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'No grades added yet.',
                style: TextStyle(color: AppColors.muted),
              ),
            )
          else
            ...grades.map(
              (grade) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  backgroundColor: AppColors.accent,
                  child: Icon(
                    Icons.grade_outlined,
                    color: AppColors.primary,
                  ),
                ),
                title: Text(
                  grade.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
                subtitle: Text(
                  'Coefficient: ${grade.coefficient}',
                  style: const TextStyle(color: AppColors.muted),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${grade.score.toStringAsFixed(2)}/20',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') {
                          _openGradeDialog(subject, grade: grade);
                        } else if (value == 'delete') {
                          _deleteGrade(grade);
                        }
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: 'edit',
                          child: Text('Edit'),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text('Delete'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _openGradeDialog(subject),
              icon: const Icon(Icons.add),
              label: const Text('Add Grade'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    final subjects = appState.subjects;
    final grades = appState.grades;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Track your academic progress.',
            style: TextStyle(color: AppColors.muted, fontSize: 15),
          ),

          const SizedBox(height: 24),

          _buildAverageCard(appState.weightedAverage),

          const SizedBox(height: 28),

          const Text(
            'My Subjects',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.text,
            ),
          ),

          const SizedBox(height: 16),

          if (subjects.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(
                      Icons.school_outlined,
                      size: 55,
                      color: AppColors.muted,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'No subjects available',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Add a subject before recording your grades.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.muted),
                    ),
                  ],
                ),
              ),
            )
          else
            ...subjects.map((subject) {
              final subjectGrades = grades
                  .where((grade) => grade.subjectId == subject.id)
                  .toList();

              return _buildSubjectCard(
                subject,
                subjectGrades,
                appState.subjectAverage(subject.id),
              );
            }),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
