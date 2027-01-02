import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tracker/app/goal_tracker_app.dart';
import 'package:goal_tracker/data/backup/backup_files.dart';
import 'package:goal_tracker/domain/app_backup.dart';
import 'package:goal_tracker/domain/cumulative_goal.dart';

import 'support/fake_cumulative_goal_repository.dart';
import 'support/fake_daily_habit_repository.dart';
import 'support/fake_goal_library.dart';
import 'support/fake_latest_value_repository.dart';
import 'support/fake_manual_goal_repository.dart';

void main() {
  testWidgets(
    'requires confirmation and refreshes home after all-data restore',
    (tester) async {
      final goals = FakeCumulativeGoalRepository();
      final repository = _BackupRepository(goals);
      final files = _Files();
      await tester.pumpWidget(
        GoalTrackerApp(
          repository: goals,
          habitRepository: FakeDailyHabitRepository(),
          manualRepository: FakeManualGoalRepository(),
          latestRepository: FakeLatestValueRepository(),
          library: FakeGoalLibrary(),
          appBackup: repository,
          backupFiles: files,
          today: () => _day,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byTooltip('バックアップ'), findsNothing);
      expect(find.text('バックアップ'), findsNothing);
      await tester.tap(find.text('設定'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('累積目標1件のバックアップ'));
      await tester.pumpAndSettle();
      expect(find.text('バックアップを選ぶ'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      await tester.tap(find.text('バックアップ'));
      await tester.pumpAndSettle();
      expect(find.text('全件バックアップ'), findsOneWidget);

      await tester.tap(find.text('全件を書き出す'));
      await tester.pumpAndSettle();
      expect(files.fileName, 'goal-tracker-all.json');

      await tester.tap(find.text('全件バックアップを選ぶ'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('目標1件と記録1件を復元します。'), findsOneWidget);
      await tester.tap(find.text('キャンセル'));
      await tester.pumpAndSettle();
      expect(await goals.loadAll(), isEmpty);

      await tester.tap(find.text('全件バックアップを選ぶ'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('復元する'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ホーム'));
      await tester.pumpAndSettle();
      expect(find.text('残り 3 回'), findsOneWidget);
      await tester.tap(find.text('設定'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('バックアップ'));
      await tester.pumpAndSettle();
      expect(find.text('全件バックアップを選ぶ'), findsNothing);
      expect(find.text('復元は目標と記録が空の環境で利用できます。'), findsOneWidget);
    },
  );
}

final _day = DateTime.utc(2027, 1, 1);

class _BackupRepository implements AppBackupRepository {
  _BackupRepository(this.goals);

  final FakeCumulativeGoalRepository goals;

  @override
  Future<Uint8List> export(DateTime now) async => Uint8List.fromList([1]);

  @override
  Future<PreparedAppBackup> inspect(Uint8List bytes) async => _Backup();

  @override
  Future<bool> canRestoreIntoEmpty() => goals.canRestoreIntoEmpty();

  @override
  Future<bool> restoreIntoEmpty(PreparedAppBackup backup) =>
      goals.restoreIntoEmpty(
        CumulativeGoal(
          name: '架空の目標',
          target: 5,
          startsOn: _day,
          contributions: [Contribution(day: _day, count: 2)],
        ),
      );
}

class _Backup implements PreparedAppBackup {
  @override
  BackupCounts get counts => (goals: 1, records: 1);
}

class _Files implements BackupFiles {
  String? fileName;

  @override
  Future<Uint8List?> open({required String mimeType}) async => Uint8List(1);

  @override
  Future<bool> save({
    required String mimeType,
    required String fileName,
    required Uint8List contents,
  }) async {
    this.fileName = fileName;
    return true;
  }
}
