import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tracker/app/goal_tracker_app.dart';
import 'package:goal_tracker/data/backup/backup_files.dart';
import 'package:goal_tracker/data/backup/cumulative_backup_codec.dart';
import 'package:goal_tracker/domain/app_backup.dart';
import 'package:goal_tracker/domain/cumulative_goal.dart';
import 'package:goal_tracker/domain/daily_habit.dart';
import 'package:goal_tracker/domain/manual_goal.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_goal_library.dart';
import 'support/fake_cumulative_goal_repository.dart';
import 'support/fake_daily_habit_repository.dart';
import 'support/fake_manual_goal_repository.dart';
import 'support/fake_latest_value_repository.dart';

void main() {
  const codec = CumulativeBackupCodec();
  final day = DateTime.utc(2027, 1, 1);
  final source = CumulativeGoal(
    name: 'テスト用の目標',
    target: 100,
    startsOn: day,
    contributions: [Contribution(day: day, count: 25)],
  );

  Future<void> openBackup(
    WidgetTester tester,
    FakeCumulativeGoalRepository repository,
    _Files files, {
    FakeDailyHabitRepository? habits,
    FakeManualGoalRepository? manual,
  }) async {
    await tester.pumpWidget(
      GoalTrackerApp(
        habitRepository: habits ?? FakeDailyHabitRepository(),
        manualRepository: manual ?? FakeManualGoalRepository(),
        latestRepository: FakeLatestValueRepository(),
        library: FakeGoalLibrary(),
        repository: repository,
        today: () => day,
        backupFiles: files,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('設定'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('累積目標1件のバックアップ'));
    await tester.pumpAndSettle();
  }

  for (final (name, hasHabit, hasManual) in [
    ('empty', false, false),
    ('habit only', true, false),
    ('manual goal only', false, true),
  ]) {
    testWidgets('matches restore eligibility in the test app: $name', (
      tester,
    ) async {
      final habits = FakeDailyHabitRepository([
        if (hasHabit) DailyHabit(name: '架空の習慣', startsOn: day),
      ]);
      final manual = FakeManualGoalRepository();
      if (hasManual) {
        await manual.create(ManualGoal(name: '架空の手動目標', startsOn: day));
      }
      final repository = FakeCumulativeGoalRepository.withOtherGoals(
        hasOtherGoals: () async =>
            (await habits.loadAll()).isNotEmpty ||
            (await manual.loadAll()).isNotEmpty,
      );

      await openBackup(
        tester,
        repository,
        _Files(),
        habits: habits,
        manual: manual,
      );
      final canRestore = !hasHabit && !hasManual;
      expect(
        find.text('バックアップを選ぶ'),
        canRestore ? findsOneWidget : findsNothing,
      );
      expect(await repository.restoreIntoEmpty(source), canRestore);
    });
  }

  testWidgets('exports only when a goal exists', (tester) async {
    final repository = FakeCumulativeGoalRepository([source]);
    final files = _Files();
    await openBackup(tester, repository, files);

    expect(find.text('バックアップを選ぶ'), findsNothing);
    await tester.tap(find.text('バックアップを書き出す'));
    await tester.pumpAndSettle();
    expect(find.text('バックアップを書き出しました。'), findsOneWidget);
    expect(codec.decode(files.exported!).progressOn(day)!.remaining, 75);
  });

  testWidgets('exports only the selected goal when several are available', (
    tester,
  ) async {
    final second = CumulativeGoal(name: '別の目標', target: 40, startsOn: day);
    final repository = FakeCumulativeGoalRepository([source, second]);
    final files = _Files();
    await openBackup(tester, repository, files);

    final export = find.widgetWithText(FilledButton, 'バックアップを書き出す');
    expect(tester.widget<FilledButton>(export).onPressed, isNull);
    expect(find.text('バックアップを選ぶ'), findsNothing);
    await tester.tap(find.byType(DropdownButton<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('別の目標（40 回）').last);
    await tester.pumpAndSettle();
    await tester.tap(export);
    await tester.pumpAndSettle();
    final saved = codec.decode(files.exported!);
    expect(saved.name, second.name);
    expect(saved.contributions, isEmpty);
  });

  testWidgets('imports only after confirmation and refreshes the home', (
    tester,
  ) async {
    final repository = FakeCumulativeGoalRepository();
    final files = _Files()..selected = codec.encode(source);
    await openBackup(tester, repository, files);
    await tester.tap(find.text('バックアップを選ぶ'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('目標1件と記録1件を復元します。'), findsOneWidget);
    await tester.tap(find.text('キャンセル'));
    await tester.pumpAndSettle();
    expect(await repository.loadAll(), isEmpty);

    await tester.tap(find.text('バックアップを選ぶ'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('復元する'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ホーム'));
    await tester.pumpAndSettle();
    expect(find.text('残り 75 回'), findsOneWidget);
    expect((await repository.loadAll()).single.goal.contributions.length, 1);
  });

  testWidgets(
    'unlocks the backup screen after timeout and lets the user retry',
    (tester) async {
      final repository = FakeCumulativeGoalRepository();
      final files = _Files()
        ..openError = PlatformException(code: 'file_timeout');
      await openBackup(tester, repository, files);

      await tester.tap(find.text('バックアップを選ぶ'));
      await tester.pumpAndSettle();
      expect(
        find.text('ファイルの読み込みが時間内に終わりませんでした。保存場所を確認してやり直してください。'),
        findsOneWidget,
      );
      expect(await repository.loadAll(), isEmpty);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, '設定'), findsOneWidget);

      files.openError = null;
      files.selected = codec.encode(source);
      await tester.tap(find.text('累積目標1件のバックアップ'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('バックアップを選ぶ'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('復元する'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ホーム'));
      await tester.pumpAndSettle();
      expect(find.text('残り 75 回'), findsOneWidget);
    },
  );

  testWidgets(
    'leaves the store empty after a malformed file or picker cancel',
    (tester) async {
      final repository = FakeCumulativeGoalRepository();
      final files = _Files();
      await openBackup(tester, repository, files);
      await tester.tap(find.text('バックアップを選ぶ'));
      await tester.pumpAndSettle();
      expect(await repository.loadAll(), isEmpty);

      files.selected = Uint8List.fromList([255]);
      await tester.tap(find.text('バックアップを選ぶ'));
      await tester.pumpAndSettle();
      expect(
        find.text('復元できませんでした。Goal Trackerのバックアップを選んでください。'),
        findsOneWidget,
      );
      expect(await repository.loadAll(), isEmpty);
    },
  );
}

class _Files implements BackupFiles {
  Uint8List? selected;
  Uint8List? exported;
  PlatformException? openError;

  @override
  Future<T?> open<T>({
    required String mimeType,
    required Future<T> Function(Stream<List<int>>) read,
  }) async {
    if (openError case final error?) throw error;
    final bytes = selected;
    return bytes == null ? null : read(Stream.value(bytes));
  }

  @override
  Future<bool> save({
    required String mimeType,
    required String fileName,
    required Future<void> Function(BackupTextWriter) write,
  }) async {
    final buffer = StringBuffer();
    await write((text) async {
      buffer.write(text);
    });
    exported = Uint8List.fromList(utf8.encode(buffer.toString()));
    return true;
  }
}
