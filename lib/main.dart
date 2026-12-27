import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/widgets.dart';

import 'app/goal_tracker_app.dart';
import 'data/backup/app_backup_repository.dart';
import 'data/daily_habit_repository.dart';
import 'data/goal_database.dart';
import 'data/goal_library.dart';
import 'data/goal_journal_repository.dart';
import 'data/manual_goal_repository.dart';
import 'data/latest_value_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final database = GoalDatabase(driftDatabase(name: 'goal_tracker'));
  runApp(
    GoalTrackerApp(
      repository: DriftCumulativeGoalRepository(database),
      habitRepository: DriftDailyHabitRepository(database),
      manualRepository: DriftManualGoalRepository(database),
      latestRepository: DriftLatestValueRepository(database),
      library: DriftGoalLibrary(database),
      journalRepository: DriftGoalJournalRepository(database),
      appBackup: DriftAppBackupRepository(database),
      today: DateTime.now,
    ),
  );
}
