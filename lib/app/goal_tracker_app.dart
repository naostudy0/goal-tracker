import 'package:material_ui/material_ui.dart';

import '../domain/cumulative_goal_repository.dart';
import '../features/goals/cumulative_goal_screen.dart';

class GoalTrackerApp extends StatelessWidget {
  const GoalTrackerApp({
    super.key,
    required this.repository,
    required this.today,
  });

  final CumulativeGoalRepository repository;
  final DateTime Function() today;

  @override
  Widget build(BuildContext context) {
    const seedColor = Color(0xFF2B6655);
    return MaterialApp(
      title: 'Goal Tracker',
      locale: const Locale('ja'),
      supportedLocales: const [Locale('ja')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(colorSchemeSeed: seedColor),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: seedColor,
      ),
      home: CumulativeGoalScreen(repository: repository, today: today),
    );
  }
}
