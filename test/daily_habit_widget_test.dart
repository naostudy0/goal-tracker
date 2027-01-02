import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tracker/app/goal_tracker_app.dart';
import 'package:goal_tracker/domain/daily_habit.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_goal_library.dart';
import 'support/fake_cumulative_goal_repository.dart';
import 'support/fake_daily_habit_repository.dart';
import 'support/fake_manual_goal_repository.dart';
import 'support/fake_latest_value_repository.dart';

void main() {
  final first = DateTime.utc(2027, 1, 1);
  final third = DateTime.utc(2027, 1, 3);

  testWidgets('creates a habit and undoes a one-tap check', (tester) async {
    final repository = FakeDailyHabitRepository();
    await tester.pumpWidget(
      GoalTrackerApp(
        repository: FakeCumulativeGoalRepository(),
        habitRepository: repository,
        manualRepository: FakeManualGoalRepository(),
        latestRepository: FakeLatestValueRepository(),
        library: FakeGoalLibrary(),
        today: () => first,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('最初の目標を作る'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('毎日の習慣'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'ストレッチ');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(find.text('今日 未記録'), findsOneWidget);
    await tester.tap(find.text('実施した'));
    await tester.pumpAndSettle();
    expect(find.text('今日 実施'), findsOneWidget);
    expect(find.text('実施率 100.0%（1/1日）'), findsOneWidget);
    await tester.tap(find.text('取り消す'));
    await tester.pumpAndSettle();
    expect(find.text('今日 未記録'), findsOneWidget);
    expect((await repository.loadAll()).single.habit.checks, isEmpty);
  });

  testWidgets('waits for the habit save before opening its history', (
    tester,
  ) async {
    final repository = _SlowHabitRepository([
      DailyHabit(name: 'ストレッチ', startsOn: first),
    ]);
    await tester.pumpWidget(
      GoalTrackerApp(
        repository: FakeCumulativeGoalRepository(),
        habitRepository: repository,
        manualRepository: FakeManualGoalRepository(),
        latestRepository: FakeLatestValueRepository(),
        library: FakeGoalLibrary(),
        today: () => first,
      ),
    );
    await tester.pumpAndSettle();
    final name = find.widgetWithText(TextButton, 'ストレッチ');

    await tester.tap(find.text('実施した'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextButton>(name).onPressed, isNull);
    await tester.tap(name);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'ホーム'), findsOneWidget);

    repository.saved.complete();
    await tester.pumpAndSettle();
    expect(tester.widget<TextButton>(name).onPressed, isNotNull);
    await tester.tap(name);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'ホーム'), findsNothing);
    expect(find.text('実施率 100.0%（1/1日）'), findsOneWidget);
  });

  testWidgets('fills a missing past check and refreshes home progress', (
    tester,
  ) async {
    final repository = FakeDailyHabitRepository([
      DailyHabit(name: 'ストレッチ', startsOn: first, checks: {first: true}),
    ]);
    await tester.pumpWidget(
      GoalTrackerApp(
        repository: FakeCumulativeGoalRepository(),
        habitRepository: repository,
        manualRepository: FakeManualGoalRepository(),
        latestRepository: FakeLatestValueRepository(),
        library: FakeGoalLibrary(),
        today: () => third,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('実施率 50.0%（1/2日）'), findsOneWidget);
    await tester.tap(find.text('ストレッチ'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('記録を訂正').at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('未実施').hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('未実施'), findsOneWidget);
    await tester.tap(find.byTooltip('記録を訂正').at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('実施').hitTestable().last);
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('実施率 100.0%（2/2日）'), findsOneWidget);
    expect(find.text('連続 2日'), findsOneWidget);
  });
}

class _SlowHabitRepository extends FakeDailyHabitRepository {
  _SlowHabitRepository(super.habits);

  final saved = Completer<void>();

  @override
  Future<void> saveCheck({
    required int habitId,
    required DateTime day,
    required DateTime today,
    required bool? performed,
  }) async {
    await saved.future;
    await super.saveCheck(
      habitId: habitId,
      day: day,
      today: today,
      performed: performed,
    );
  }
}
