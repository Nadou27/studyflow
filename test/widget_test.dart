import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:studyflow/main.dart';
import 'package:studyflow/state/app_state.dart';

import 'support/memory_storage.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
  });
  testWidgets('all five main tabs are accessible', (tester) async {
    final state = AppState(storage: MemoryStorage());
    await state.load();
    await tester.pumpWidget(StudyFlowApp(state: state, useInter: false));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      0,
    );
    const tabs = ['Home', 'Planner', 'Focus', 'Grades', 'Insights'];
    for (final i in [1, 2, 3, 4, 0]) {
      await tester.tap(find.widgetWithText(NavigationDestination, tabs[i]));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        i,
      );
    }
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });
}
