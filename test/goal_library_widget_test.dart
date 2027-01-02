import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:goal_tracker/app/goal_tracker_app.dart';
import 'package:goal_tracker/domain/cumulative_goal.dart';
import 'package:goal_tracker/domain/daily_habit.dart';
import 'package:goal_tracker/domain/goal_library.dart';

import 'support/fake_cumulative_goal_repository.dart';
import 'support/fake_daily_habit_repository.dart';
import 'support/fake_goal_library.dart';
import 'support/fake_latest_value_repository.dart';
import 'support/fake_manual_goal_repository.dart';

void main() {
  testWidgets('finds a closed goal by year and opens read-only history', (
    tester,
  ) async {
    final start = DateTime.utc(2027, 1, 1);
    await tester.pumpWidget(
      GoalTrackerApp(
        repository: FakeCumulativeGoalRepository([
          CumulativeGoal(
            name: '終了した架空目標',
            target: 100,
            startsOn: start,
            contributions: [Contribution(day: start, count: 25)],
          ).revise(target: 110, endsOn: null, today: start),
        ]),
        habitRepository: FakeDailyHabitRepository(),
        manualRepository: FakeManualGoalRepository(),
        latestRepository: FakeLatestValueRepository(),
        library: FakeGoalLibrary([
          GoalListEntry(
            key: (kind: GoalKind.cumulative, id: 1),
            name: '終了した架空目標',
            startsOn: start,
            endsOn: null,
            closedOn: start,
            description: null,
            reason: null,
            recordCount: 1,
          ),
        ]),
        today: () => DateTime.utc(2028, 1, 3),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('終了した架空目標'), findsNothing);
    await tester.tap(find.text('目標'));
    await tester.pumpAndSettle();
    expect(find.text('2028年'), findsOneWidget);
    await tester.tap(find.byTooltip('前年'));
    await tester.pumpAndSettle();
    expect(find.text('終了済み'), findsOneWidget);
    expect(find.text('通算 25 / 110 回'), findsOneWidget);
    await tester.tap(find.text('終了した架空目標'));
    await tester.pumpAndSettle();
    expect(find.text('25 回'), findsOneWidget);
    await tester.tap(find.text('25 回'));
    await tester.pumpAndSettle();
    expect(find.byType(TextFormField), findsNothing);
    expect(find.text('記録を追加'), findsNothing);
    final graph = find.text('残り回数のグラフ');
    await tester.ensureVisible(graph);
    await tester.tap(graph);
    await tester.pumpAndSettle();
    expect(find.text('実績（実線） 残り 85 回'), findsOneWidget);
    expect(find.text('目標条件の履歴'), findsOneWidget);
    await tester.tap(find.byTooltip('目標の操作'));
    await tester.pumpAndSettle();
    expect(find.text('目標を終了'), findsNothing);
    await tester.tap(find.text('目標を削除'));
    await tester.pumpAndSettle();
    expect(find.text('「終了した架空目標」と記録1件を削除します。'), findsOneWidget);
    await tester.tap(find.text('キャンセル'));
    await tester.pumpAndSettle();
    expect(find.text('25 回'), findsOneWidget);
  });

  testWidgets('a closed habit only counts days through its closing date', (
    tester,
  ) async {
    final start = DateTime.utc(2027, 1, 1);
    final closed = DateTime.utc(2027, 1, 2);
    await tester.pumpWidget(
      GoalTrackerApp(
        repository: FakeCumulativeGoalRepository(),
        habitRepository: FakeDailyHabitRepository([
          DailyHabit(name: '終了した習慣', startsOn: start, checks: {start: true}),
        ]),
        manualRepository: FakeManualGoalRepository(),
        latestRepository: FakeLatestValueRepository(),
        library: FakeGoalLibrary([
          GoalListEntry(
            key: (kind: GoalKind.habit, id: 1),
            name: '終了した習慣',
            startsOn: start,
            endsOn: null,
            closedOn: closed,
            description: null,
            reason: null,
            recordCount: 1,
          ),
        ]),
        today: () => DateTime.utc(2027, 1, 7),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('目標'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('終了した習慣'));
    await tester.pumpAndSettle();
    expect(find.textContaining('50.0%（1/2日）'), findsOneWidget);
    expect(find.byTooltip('記録を訂正'), findsNothing);
  });

  for (final resumeBeforeConfirm in [true, false]) {
    testWidgets(
      resumeBeforeConfirm
          ? 'goal closing survives a catalog reload during confirmation'
          : 'goal closing refreshes after switching tabs while saving',
      (tester) async {
        final day = DateTime.utc(2027, 1, 3);
        final library = _DelayedLibrary([
          GoalListEntry(
            key: (kind: GoalKind.cumulative, id: 1),
            name: '架空の目標',
            startsOn: day,
            endsOn: null,
            closedOn: null,
            description: null,
            reason: null,
            recordCount: 0,
          ),
        ]);
        await tester.pumpWidget(
          GoalTrackerApp(
            repository: FakeCumulativeGoalRepository([
              CumulativeGoal(name: '架空の目標', target: 10, startsOn: day),
            ]),
            habitRepository: FakeDailyHabitRepository(),
            manualRepository: FakeManualGoalRepository(),
            latestRepository: FakeLatestValueRepository(),
            library: library,
            today: () => day,
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('目標'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('目標の操作'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('目標を終了'));
        await tester.pumpAndSettle();

        if (resumeBeforeConfirm) {
          final load = library.loading = Completer<void>();
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.inactive,
          );
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.resumed,
          );
          await tester.pump(const Duration(milliseconds: 350));
          await tester.tap(find.text('終了する'));
          await tester.pump(const Duration(milliseconds: 350));
          load.complete();
          await tester.pumpAndSettle();
        } else {
          final save = library.saving = Completer<void>();
          await tester.tap(find.text('終了する'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('ホーム'));
          await tester.pumpAndSettle();
          save.complete();
          await tester.pumpAndSettle();
          await tester.tap(find.text('目標'));
          await tester.pumpAndSettle();
        }
        expect(library.closedOn, day);
        expect(find.text('終了済み'), findsOneWidget);
      },
    );
  }
}

class _DelayedLibrary extends FakeGoalLibrary {
  _DelayedLibrary(super.entries);
  Completer<void>? loading;
  Completer<void>? saving;
  DateTime? closedOn;

  @override
  Future<List<GoalListEntry>> loadAll() async {
    await loading?.future;
    return [
      for (final entry in entries)
        GoalListEntry(
          key: entry.key,
          name: entry.name,
          startsOn: entry.startsOn,
          endsOn: entry.endsOn,
          closedOn: closedOn,
          description: entry.description,
          reason: entry.reason,
          recordCount: entry.recordCount,
        ),
    ];
  }

  @override
  Future<void> close(GoalKey key, DateTime today) async {
    await saving?.future;
    closedOn = today;
  }
}
