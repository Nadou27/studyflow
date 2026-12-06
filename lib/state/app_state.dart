import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/subject.dart';
import '../models/task.dart';
import '../models/grade.dart';
import '../models/study_session.dart';
import '../services/storage_service.dart';

class AppState extends ChangeNotifier {
  AppState({required StorageService storage}) : _storage = storage;
  final StorageService _storage;
  _Snapshot _data = _Snapshot();
  Future<void> _queue = Future<void>.value();
  List<Subject> get subjects => List.unmodifiable(_data.subjects);
  List<Task> get tasks => List.unmodifiable(_data.tasks);
  List<Grade> get grades => List.unmodifiable(_data.grades);
  List<StudySession> get studySessions => List.unmodifiable(_data.sessions);

  Future<void> load() async {
    final raw = await _storage.read();
    _data = raw == null
        ? _Snapshot()
        : _Snapshot.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    notifyListeners();
  }

  // Serialize writes. Publish only after storage accepts the new snapshot.
  Future<void> _change(void Function(_Snapshot draft) edit) {
    final operation = _queue.then((_) async {
      final draft = _data.copy();
      edit(draft);
      await _storage.write(jsonEncode(draft.toJson()));
      _data = draft;
      notifyListeners();
    });
    _queue = operation.then<void>(
      (_) {},
      onError: (Object error, StackTrace stack) {},
    );
    return operation;
  }

  void _checkSubject(_Snapshot draft, String id) {
    if (!draft.subjects.any((s) => s.id == id)) {
      throw ArgumentError('Select an existing subject.');
    }
  }

  void _checkId(String id) {
    if (id.trim().isEmpty) throw ArgumentError('An ID is required.');
  }

  Subject? subjectById(String id) {
    for (final subject in _data.subjects) {
      if (subject.id == id) return subject;
    }
    return null;
  }

  Task? taskById(String id) {
    for (final task in _data.tasks) {
      if (task.id == id) return task;
    }
    return null;
  }

  Future<void> addSubject(Subject subject) => _change((draft) {
    _checkId(subject.id);
    final name = subject.name.trim();
    if (name.isEmpty) throw ArgumentError('Subject name is required.');
    if (draft.subjects.any(
      (s) => s.id == subject.id || s.name.toLowerCase() == name.toLowerCase(),
    )) {
      throw ArgumentError('This subject already exists.');
    }
    draft.subjects.add(
      Subject(id: subject.id, name: name, colorValue: subject.colorValue),
    );
  });
  Future<void> saveTask(Task task) => _change((draft) {
    _checkId(task.id);
    _checkSubject(draft, task.subjectId);
    if (task.title.trim().isEmpty) {
      throw ArgumentError('Task title is required.');
    }
    final normalized = task.copyWith(
      title: task.title.trim(),
      dueDate: _day(task.dueDate),
    );
    final index = draft.tasks.indexWhere((t) => t.id == task.id);
    if (index < 0) {
      draft.tasks.add(normalized);
    } else {
      draft.tasks[index] = normalized;
    }
  });
  Future<void> deleteTask(String id) => _change((draft) {
    draft.tasks.removeWhere((t) => t.id == id);
  });
  Future<void> setTaskCompleted(String id, bool value) => _change((draft) {
    final index = draft.tasks.indexWhere((t) => t.id == id);
    if (index < 0) throw ArgumentError('Task not found.');
    draft.tasks[index] = draft.tasks[index].copyWith(isCompleted: value);
  });
  Future<void> saveGrade(Grade grade) => _change((draft) {
    _checkId(grade.id);
    _checkSubject(draft, grade.subjectId);
    if (!grade.score.isFinite ||
        grade.score < 0 ||
        grade.score > 20 ||
        !grade.coefficient.isFinite ||
        grade.coefficient <= 0) {
      throw ArgumentError(
        'Use a grade from 0 to 20 and a positive coefficient.',
      );
    }
    final index = draft.grades.indexWhere((g) => g.id == grade.id);
    if (index < 0) {
      draft.grades.add(grade);
    } else {
      draft.grades[index] = grade;
    }
  });
  Future<void> deleteGrade(String id) => _change((draft) {
    draft.grades.removeWhere((g) => g.id == id);
  });
  Future<void> addStudySession(StudySession session) => _change((draft) {
    _checkId(session.id);
    if (draft.sessions.any((s) => s.id == session.id)) return;
    _checkSubject(draft, session.subjectId);
    if (session.durationMinutes <= 0) {
      throw ArgumentError('Session duration must be positive.');
    }
    draft.sessions.add(session);
  });

  static DateTime _day(DateTime date) {
    final local = date.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  static DateTime _offset(DateTime day, int days) =>
      DateTime(day.year, day.month, day.day + days);
  List<Task> tasksForDate(DateTime date) => List.unmodifiable(
    _data.tasks.where((t) => _day(t.dueDate) == _day(date)),
  );
  List<Task> get todayTasks => tasksForDate(DateTime.now());
  List<Task> upcomingTasks({DateTime? now}) {
    final today = _day(now ?? DateTime.now());
    return _data.tasks
        .where((t) => !t.isCompleted && _day(t.dueDate).isAfter(today))
        .toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
  }

  int get completedTaskCount => _data.tasks.where((t) => t.isCompleted).length;
  int get pendingTaskCount => _data.tasks.length - completedTaskCount;
  static double _percentage(Iterable<Task> list) => list.isEmpty
      ? 0.0
      : 100.0 * list.where((t) => t.isCompleted).length / list.length;
  double get completionPercentage => _percentage(_data.tasks);
  double dailyCompletion(DateTime date) => _percentage(tasksForDate(date));
  double get dailyCompletionPercentage => dailyCompletion(DateTime.now());
  int studyMinutesForDate(DateTime date) => _data.sessions
      .where((s) => _day(s.completedAt) == _day(date))
      .fold(0, (sum, s) => sum + s.durationMinutes);
  int get todayStudyMinutes => studyMinutesForDate(DateTime.now());
  List<StudySession> sessionsForWeek({DateTime? now}) {
    final day = _day(now ?? DateTime.now());
    final monday = _offset(day, 1 - day.weekday);
    final end = _offset(monday, 7);
    return List.unmodifiable(
      _data.sessions.where(
        (s) => !s.completedAt.isBefore(monday) && s.completedAt.isBefore(end),
      ),
    );
  }

  int weeklyStudyMinutes({DateTime? now}) =>
      sessionsForWeek(now: now).fold(0, (sum, s) => sum + s.durationMinutes);
  Map<String, int> weeklyMinutesBySubject({DateTime? now}) {
    final result = <String, int>{};
    for (final s in sessionsForWeek(now: now)) {
      result.update(
        s.subjectId,
        (v) => v + s.durationMinutes,
        ifAbsent: () => s.durationMinutes,
      );
    }
    return result;
  }

  double? get weightedAverage => averageForGrades(_data.grades);
  double? subjectAverage(String id) =>
      averageForGrades(_data.grades.where((g) => g.subjectId == id));
  static double? averageForGrades(Iterable<Grade> grades) {
    double total = 0, weights = 0;
    for (final grade in grades) {
      total += grade.score * grade.coefficient;
      weights += grade.coefficient;
    }
    return weights == 0 ? null : total / weights;
  }
}

class _Snapshot {
  _Snapshot({
    List<Subject>? subjects,
    List<Task>? tasks,
    List<Grade>? grades,
    List<StudySession>? sessions,
  }) : subjects = subjects ?? [],
       tasks = tasks ?? [],
       grades = grades ?? [],
       sessions = sessions ?? [];
  final List<Subject> subjects;
  final List<Task> tasks;
  final List<Grade> grades;
  final List<StudySession> sessions;
  _Snapshot copy() => _Snapshot(
    subjects: [...subjects],
    tasks: [...tasks],
    grades: [...grades],
    sessions: [...sessions],
  );
  Map<String, dynamic> toJson() => {
    'schemaVersion': 1,
    'subjects': subjects.map((s) => s.toJson()).toList(),
    'tasks': tasks.map((t) => t.toJson()).toList(),
    'grades': grades.map((g) => g.toJson()).toList(),
    'studySessions': sessions.map((s) => s.toJson()).toList(),
  };
  factory _Snapshot.fromJson(Map<String, dynamic> json) {
    if (json['schemaVersion'] != 1) {
      throw const FormatException('Unsupported StudyFlow storage version.');
    }
    return _Snapshot(
      subjects: (json['subjects'] as List)
          .map((e) => Subject.fromJson(e as Map<String, dynamic>))
          .toList(),
      tasks: (json['tasks'] as List)
          .map((e) => Task.fromJson(e as Map<String, dynamic>))
          .toList(),
      grades: (json['grades'] as List)
          .map((e) => Grade.fromJson(e as Map<String, dynamic>))
          .toList(),
      sessions: (json['studySessions'] as List)
          .map((e) => StudySession.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
