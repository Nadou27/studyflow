import 'package:flutter_test/flutter_test.dart';

import 'package:studyflow/models/subject.dart';
import 'package:studyflow/models/task.dart';
import 'package:studyflow/models/grade.dart';
import 'package:studyflow/models/study_session.dart';
import 'package:studyflow/state/app_state.dart';

import 'support/memory_storage.dart';

void main() {
  late MemoryStorage storage;
  late AppState state;
  final monday = DateTime(2026, 11, 30);
  final thursday = DateTime(2026, 12, 3);
  setUp(() async {
    storage = MemoryStorage();
    state = AppState(storage: storage);
    await state.load();
    await state.addSubject(const Subject(id: 's1', name: 'Database'));
  });
  tearDown(() => state.dispose());
  test('task lifecycle and JSON reload', () async {
    await state.saveTask(
      Task(id: 't1', subjectId: 's1', title: 'SQL', dueDate: thursday),
    );
    await state.setTaskCompleted('t1', true);
    expect(state.dailyCompletion(thursday), 100);
    expect(state.pendingTaskCount, 0);
    final restored = AppState(storage: storage);
    await restored.load();
    expect(restored.taskById('t1')?.isCompleted, true);
    expect(restored.subjectById('s1')?.name, 'Database');
    restored.dispose();
    await state.deleteTask('t1');
    expect(state.tasks, isEmpty);
  });
  test('grades validate and weighted average updates', () async {
    await state.saveGrade(
      const Grade(id: 'g1', subjectId: 's1', score: 12, coefficient: 1),
    );
    await state.saveGrade(
      const Grade(id: 'g2', subjectId: 's1', score: 18, coefficient: 2),
    );
    expect(state.weightedAverage, 16);
    await expectLater(
      state.saveGrade(
        const Grade(id: 'bad', subjectId: 's1', score: 21, coefficient: 1),
      ),
      throwsArgumentError,
    );
    await state.deleteGrade('g2');
    expect(state.weightedAverage, 12);
  });
  test('session deduplication and weekly calculation', () async {
    final session = StudySession(
      id: 'a',
      subjectId: 's1',
      completedAt: thursday,
      durationMinutes: 25,
    );
    await state.addStudySession(session);
    await state.addStudySession(session);
    await state.addStudySession(
      StudySession(
        id: 'b',
        subjectId: 's1',
        completedAt: monday.subtract(const Duration(days: 1)),
        durationMinutes: 30,
      ),
    );
    expect(state.studySessions.length, 2);
    expect(state.studyMinutesForDate(thursday), 25);
    expect(state.weeklyStudyMinutes(now: thursday), 25);
    expect(state.weeklyMinutesBySubject(now: thursday), {'s1': 25});
  });
  test(
    'failed write does not publish a change and subsequent writes work',
    () async {
      storage.failWrites = true;
      await expectLater(
        state.addSubject(const Subject(id: 's2', name: 'BI')),
        throwsStateError,
      );
      expect(state.subjects.length, 1);
      storage.failWrites = false;
      await state.addSubject(const Subject(id: 's2', name: 'BI'));
      expect(state.subjects.length, 2);
    },
  );
  test('concurrent saves keep both records', () async {
    await Future.wait([
      state.addSubject(const Subject(id: 's2', name: 'BI')),
      state.addSubject(const Subject(id: 's3', name: 'Statistics')),
    ]);
    expect(state.subjects.length, 3);
  });
}
