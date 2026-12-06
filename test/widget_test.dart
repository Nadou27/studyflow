import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:studyflow/main.dart';
import 'package:studyflow/state/app_state.dart';

import 'support/memory_storage.dart';

void main() {
  testWidgets('all five main tabs are accessible', (tester) async {
    final state = AppState(storage: MemoryStorage());
    await state.load();
    await tester.pumpWidget(StudyFlowApp(state: state, useInter: false));
    expect(find.text('Home module'), findsOneWidget);
    for (final tab in ['Planner', 'Focus', 'Grades', 'Insights', 'Home']) {
      await tester.tap(find.widgetWithText(NavigationDestination, tab));
      await tester.pumpAndSettle();
      expect(find.text('$tab module'), findsOneWidget);
    }
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });
}
