import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tracker/app/goal_tracker_app.dart';
import 'package:goal_tracker/domain/cumulative_goal.dart';
import 'package:goal_tracker/domain/daily_habit.dart';
import 'package:goal_tracker/domain/daily_habit_repository.dart';
import 'package:goal_tracker/domain/goal_library.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_goal_library.dart';
import 'support/fake_cumulative_goal_repository.dart';
import 'support/fake_daily_habit_repository.dart';
import 'support/fake_manual_goal_repository.dart';
import 'support/fake_latest_value_repository.dart';

void main() {
  final first = DateTime.utc(2027, 1, 1);
  final second = DateTime.utc(2027, 1, 2);
  final third = DateTime.utc(2027, 1, 3);

  Finder calendarDay(WidgetTester tester, DateTime day, String status) {
    final dates = MaterialLocalizations.of(
      tester.element(find.text('記録カレンダー')),
    );
    final label = '${dates.formatFullDate(day)}、$status';
    return find.byWidgetPredicate(
      (widget) => widget is Semantics && widget.properties.label == label,
      description: label,
    );
  }

  testWidgets('habit read failures leave cumulative actions available', (
    tester,
  ) async {
    final cumulative = FakeCumulativeGoalRepository([
      CumulativeGoal(name: '架空の累積目標', target: 100, startsOn: first),
    ]);
    final habits = _FailingHabits([DailyHabit(name: '架空の習慣', startsOn: first)]);
    final library = _PartiallyFailingLibrary();
    await tester.pumpWidget(
      GoalTrackerApp(
        repository: cumulative,
        habitRepository: habits,
        manualRepository: FakeManualGoalRepository(),
        latestRepository: FakeLatestValueRepository(),
        library: library,
        today: () => first,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('毎日の習慣の目標を読み込めませんでした。'), findsOneWidget);
    expect(find.text('架空の習慣'), findsNothing);
    expect(library.loadedKinds, contains(GoalKind.cumulative));

    await tester.tap(find.text('回数を記録'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '7');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(await cumulative.loadDailyCounts(1), {first: 7});

    await tester.tap(find.text('架空の累積目標'));
    await tester.pumpAndSettle();
    expect(find.text('記録カレンダー'), findsOneWidget);
    expect(find.text('7 回'), findsOneWidget);
    await tester.tap(find.byTooltip('目標の操作'));
    await tester.pumpAndSettle();
    expect(find.text('目標条件を変更'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    habits.fail = false;
    library.fail = false;
    await tester.tap(find.text('やり直す'));
    await tester.pumpAndSettle();
    expect(find.text('架空の習慣'), findsOneWidget);
    expect(find.text('毎日の習慣の目標を読み込めませんでした。'), findsNothing);
  });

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

  for (final action in ['詳細を開く', '設定タブへ移る', '4秒待つ']) {
    testWidgets('dismisses the home habit notification: $action', (
      tester,
    ) async {
      final habits = FakeDailyHabitRepository([
        DailyHabit(name: '架空の習慣', startsOn: first),
      ]);
      await tester.pumpWidget(
        GoalTrackerApp(
          repository: FakeCumulativeGoalRepository(),
          habitRepository: habits,
          manualRepository: FakeManualGoalRepository(),
          latestRepository: FakeLatestValueRepository(),
          library: FakeGoalLibrary(),
          today: () => first,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('実施した'));
      await tester.pumpAndSettle();
      expect(find.text('実施を記録しました。'), findsOneWidget);
      if (action == '4秒待つ') {
        await tester.pump(const Duration(seconds: 4));
      } else if (action == '詳細を開く') {
        await tester.tap(find.text('架空の習慣'));
      } else {
        await tester.tap(find.text('設定'));
      }
      await tester.pumpAndSettle();
      expect(find.text('実施を記録しました。'), findsNothing);
      expect(find.text('取り消す'), findsNothing);
      expect((await habits.loadAll()).single.habit.checks, {first: true});
    });
  }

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
    await tester.tap(calendarDay(tester, second, '未記録、追加'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, '未実施'));
    await tester.pumpAndSettle();
    await tester.tap(calendarDay(tester, second, '未実施、編集'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, '記録を解除'));
    await tester.pumpAndSettle();
    await tester.tap(calendarDay(tester, second, '未記録、追加'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, '実施'));
    await tester.pumpAndSettle();
    expect(calendarDay(tester, second, '実施、編集'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('実施率 100.0%（2/2日）'), findsOneWidget);
    expect(find.text('連続 2日'), findsOneWidget);
  });

  testWidgets('keeps the seven-day correction window when changing month', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(480, 920);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final today = DateTime.utc(2027, 2, 5);
    final lastEditable = DateTime.utc(2027, 1, 29);
    final old = DateTime.utc(2027, 1, 28);
    final repository = FakeDailyHabitRepository([
      DailyHabit(name: '架空の習慣', startsOn: first, checks: {old: true}),
    ]);
    await tester.pumpWidget(
      GoalTrackerApp(
        repository: FakeCumulativeGoalRepository(),
        habitRepository: repository,
        manualRepository: FakeManualGoalRepository(),
        latestRepository: FakeLatestValueRepository(),
        library: FakeGoalLibrary(),
        today: () => today,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('架空の習慣'));
    await tester.pumpAndSettle();
    expect(calendarDay(tester, today, '今日、未記録、追加'), findsOneWidget);
    expect(
      calendarDay(tester, DateTime.utc(2027, 2, 6), '対象外、入力不可'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('前の月'));
    await tester.pumpAndSettle();
    final oldCell = calendarDay(tester, old, '実施、入力不可');
    expect(tester.widget<Semantics>(oldCell).properties.onTap, isNull);
    await tester.tap(calendarDay(tester, lastEditable, '未記録、追加'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, '実施'));
    await tester.pumpAndSettle();
    expect(calendarDay(tester, lastEditable, '実施、編集'), findsOneWidget);
  });
}

class _FailingHabits extends FakeDailyHabitRepository {
  _FailingHabits(super.habits);

  bool fail = true;

  @override
  Future<List<SavedDailyHabit>> loadAll() async {
    if (fail) throw StateError('Habit read failed');
    return super.loadAll();
  }
}

class _PartiallyFailingLibrary extends FakeGoalLibrary {
  bool fail = true;
  final loadedKinds = <GoalKind?>[];

  @override
  Future<List<GoalListEntry>> loadAll({GoalKind? kind}) async {
    loadedKinds.add(kind);
    if (fail && (kind == null || kind == GoalKind.habit)) {
      throw StateError('Habit metadata read failed');
    }
    return super.loadAll(kind: kind);
  }
}
