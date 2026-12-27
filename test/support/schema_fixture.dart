import 'package:goal_tracker/data/goal_database.dart';

/// Constructs the schema of a previously released version in a synthetic database.
Future<void> setFixtureSchemaVersion(GoalDatabase db, int version) async {
  if (version < 7) {
    await db.customStatement('DROP TABLE journal_values');
    await db.customStatement('DROP TABLE journal_entries');
    await db.customStatement('DROP TABLE journal_fields');
  }
  if (version < 6) await db.customStatement('DROP TABLE goal_profiles');
  if (version < 5) {
    await db.customStatement('DROP TABLE measurements');
    await db.customStatement('DROP TABLE latest_value_goals');
  }
  if (version < 4) {
    await db.customStatement('DROP TABLE manual_activities');
    await db.customStatement('DROP TABLE manual_goals');
  }
  if (version < 3) {
    await db.customStatement('DROP TABLE daily_habit_checks');
    await db.customStatement('DROP TABLE daily_habits');
  }
  if (version < 2) await db.customStatement('DROP TABLE goal_revisions');
  await db.customStatement('PRAGMA user_version = $version');
}
