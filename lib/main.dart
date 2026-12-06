import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'navigation/main_navigation.dart';
import 'services/storage_service.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

import 'package:intl/date_symbol_data_local.dart';

import 'screens/startup/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  final state = AppState(storage: PreferencesStorage());
  try {
    await state.load();
    runApp(StudyFlowApp(state: state));
  } catch (error) {
    state.dispose();
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Unable to load StudyFlow. Your saved data has not been reset.',
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      main();
                    },
                    child: const Text('Retry'),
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

class StudyFlowApp extends StatelessWidget {
  const StudyFlowApp({super.key, required this.state, this.useInter = true});
  final AppState state;
  final bool useInter;
  @override
  Widget build(BuildContext context) => ChangeNotifierProvider.value(
    value: state,
    child: MaterialApp(
      title: 'StudyFlow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(useInter: useInter),
      home: const SplashScreen(child: MainNavigation()),
    ),
  );
}
