import 'package:material_ui/material_ui.dart';

import '../data/backup/backup_files.dart';
import '../domain/app_backup.dart';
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
    this.appBackup,
    required this.today,
    this.backupFiles = const AndroidBackupFiles(),
  });

  final CumulativeGoalRepository repository;
  final DailyHabitRepository habitRepository;
  final ManualGoalRepository manualRepository;
  final LatestValueRepository latestRepository;
  final GoalLibrary library;
  final AppBackupRepository? appBackup;
  final GoalJournalRepository? journalRepository;
  final DateTime Function() today;
  final BackupFiles backupFiles;

  @override
  Widget build(BuildContext context) {
    const seedColor = Color(0xFF146B58);
    final light = ColorScheme.fromSeed(seedColor: seedColor).copyWith(
      primary: seedColor,
      secondaryContainer: const Color(0xFFD5EDE3),
      surface: const Color(0xFFF5F8F6),
      onSurface: const Color(0xFF202B26),
    );
    return MaterialApp(
      title: 'Goal Tracker',
      locale: const Locale('ja'),
      supportedLocales: const [Locale('ja')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        colorScheme: light,
        cardTheme: const CardThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
        ),
      ),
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
        appBackup: appBackup,
        today: today,
        backupFiles: backupFiles,
      ),
    );
  }
}
