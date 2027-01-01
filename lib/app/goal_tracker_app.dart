import 'package:material_ui/material_ui.dart';

import '../data/backup/backup_files.dart';
import '../domain/cumulative_goal_repository.dart';
import '../domain/daily_habit_repository.dart';
import '../domain/manual_goal_repository.dart';
import '../domain/latest_value_repository.dart';
import '../domain/goal_library.dart';
import '../domain/goal_journal.dart';
import '../features/goals/cumulative_goal_screen.dart';

class GoalTrackerApp extends StatelessWidget {
  const GoalTrackerApp({
    super.key,
    required this.repository,
    required this.habitRepository,
    required this.manualRepository,
    required this.latestRepository,
    required this.library,
    this.journalRepository,
    required this.today,
    this.backupFiles = const AndroidBackupFiles(),
  });

  final CumulativeGoalRepository repository;
  final DailyHabitRepository habitRepository;
  final ManualGoalRepository manualRepository;
  final LatestValueRepository latestRepository;
  final GoalLibrary library;
  final GoalJournalRepository? journalRepository;
  final DateTime Function() today;
  final BackupFiles backupFiles;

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
      home: CumulativeGoalScreen(
        repository: repository,
        habitRepository: habitRepository,
        manualRepository: manualRepository,
        latestRepository: latestRepository,
        library: library,
        journalRepository: journalRepository,
        today: today,
        backupFiles: backupFiles,
      ),
    );
  }
}
