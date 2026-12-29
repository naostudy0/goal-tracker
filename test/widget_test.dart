import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tracker/app/goal_tracker_app.dart';
import 'package:goal_tracker/domain/cumulative_goal.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_goal_library.dart';
import 'support/fake_cumulative_goal_repository.dart';
import 'support/fake_daily_habit_repository.dart';
import 'support/fake_manual_goal_repository.dart';
import 'support/fake_latest_value_repository.dart';

void main() {
  testWidgets('corrects history, confirms deletion, and refreshes the home', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(480, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final start = DateTime.utc(2027, 1, 1);
    final today = DateTime.utc(2027, 1, 3);
    final repository = FakeCumulativeGoalRepository([
      CumulativeGoal(
        name: 'スクワット',
        target: 100,
        startsOn: start,
        contributions: [Contribution(day: start, count: 25)],
      ),
    ]);
    await tester.pumpWidget(
      GoalTrackerApp(
        habitRepository: FakeDailyHabitRepository(),
        manualRepository: FakeManualGoalRepository(),
        latestRepository: FakeLatestValueRepository(),
        library: FakeGoalLibrary(),
        repository: repository,
        today: () => today,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('スクワット'));
    await tester.pumpAndSettle();
    expect(find.text('記録カレンダー'), findsOneWidget);
    BoxDecoration cellFor(DateTime day) {
      final loc = MaterialLocalizations.of(
        tester.element(find.text('記録カレンダー')),
      );
      final date = loc.formatFullDate(day);
      final cell = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            (widget.properties.label ?? '').startsWith('$date、'),
      );
      return tester
              .widget<Ink>(
                find.descendant(of: cell, matching: find.byType(Ink)),
              )
              .decoration!
          as BoxDecoration;
    }

    final available = cellFor(DateTime.utc(2027, 1, 2));
    final unavailable = cellFor(DateTime.utc(2027, 1, 4));
    expect(available.color, isNot(unavailable.color));
    expect(available.border, isNotNull);
    expect(unavailable.border, isNull);
    expect(find.text('今日'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            (widget.properties.label ?? '').endsWith('未記録、入力不可'),
      ),
      findsWidgets,
    );
    expect(find.text('25 回'), findsOneWidget);
    await tester.tap(find.text('25 回'));
    await tester.pumpAndSettle();
    expect(find.text('記録を編集'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, '25'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '10');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(find.text('10 回'), findsOneWidget);

    await tester.tap(find.text('10 回'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('削除'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('キャンセル').last);
    await tester.pumpAndSettle();
    expect(find.text('記録を編集'), findsOneWidget);
    expect((await repository.loadDailyCounts(1))[start], 10);

    await tester.tap(find.text('削除'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('削除する'));
    await tester.pumpAndSettle();
    expect(find.text('10 回'), findsNothing);
    await tester.tap(find.text('2'));
    await tester.pumpAndSettle();
    expect(find.text('記録を追加'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '0');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(find.text('0 回'), findsOneWidget);
    await tester.tap(find.text('4'));
    await tester.pumpAndSettle();
    expect(find.byType(TextFormField), findsNothing);

    await tester.tap(find.text('回数を記録'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '7');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(find.text('7 回'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('残り 93 回'), findsOneWidget);
  });

  testWidgets(
    'shows leap day in the previous month and keeps the selected month',
    (tester) async {
      tester.view.physicalSize = const Size(480, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final day = DateTime.utc(2028, 2, 29);
      final repository = FakeCumulativeGoalRepository([
        CumulativeGoal(
          name: '架空の累積目標',
          target: 100,
          startsOn: DateTime.utc(2028, 2, 28),
          contributions: [
            Contribution(day: day, count: 10),
            Contribution(day: day, count: 15),
          ],
        ),
      ]);
      await tester.pumpWidget(
        GoalTrackerApp(
          repository: repository,
          habitRepository: FakeDailyHabitRepository(),
          manualRepository: FakeManualGoalRepository(),
          latestRepository: FakeLatestValueRepository(),
          library: FakeGoalLibrary(),
          today: () => DateTime.utc(2028, 3, 1),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('架空の累積目標'));
      await tester.pumpAndSettle();
      expect(find.text('記録カレンダー'), findsOneWidget);
      expect(find.text('25 回'), findsNothing);
      await tester.tap(find.byTooltip('前の月'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('25 回'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), '30');
      await tester.tap(find.text('保存'));
      await tester.pumpAndSettle();
      expect(find.text('30 回'), findsOneWidget);
      expect(await repository.loadDailyCounts(1), {day: 30});
      await tester.tap(find.byTooltip('次の月'));
      await tester.pumpAndSettle();
      expect(find.text('30 回'), findsNothing);
      tester.view.physicalSize = const Size(320, 640);
      await tester.pumpAndSettle();
      expect(find.byType(Table), findsNothing);
      expect(find.text('今日'), findsOneWidget);
    },
  );

  testWidgets('creates a goal and records today’s contribution', (
    tester,
  ) async {
    await tester.pumpWidget(
      GoalTrackerApp(
        habitRepository: FakeDailyHabitRepository(),
        manualRepository: FakeManualGoalRepository(),
        latestRepository: FakeLatestValueRepository(),
        library: FakeGoalLibrary(),
        repository: FakeCumulativeGoalRepository(),
        today: () => DateTime(2027, 1, 1),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('最初の目標を作る'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('累積'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'スクワット');
    await tester.enterText(find.byType(TextFormField).at(1), '100');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();

    expect(find.text('残り 100 回'), findsOneWidget);
    await tester.tap(find.text('回数を記録'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    expect(
      find.widgetWithText(FilledButton, '保存').hitTestable(),
      findsOneWidget,
    );
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '-25');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(find.text('0〜999,999,999 の整数を入力してください。'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '25');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();

    expect(find.text('25 / 100 回'), findsOneWidget);
    expect(find.text('残り 75 回'), findsOneWidget);
    await tester.tap(find.text('回数を編集'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, '25'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '30');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(find.text('残り 70 回'), findsOneWidget);
    expect(find.text('残り回数のグラフ'), findsNothing);
    await tester.tap(find.text('スクワット'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('残り回数のグラフ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('残り回数のグラフ'));
    await tester.pumpAndSettle();
    expect(find.text('実績（実線） 残り 70 回'), findsOneWidget);
    expect(find.textContaining('理想（破線）'), findsNothing);
  });

  testWidgets('adds another cumulative goal and records against its own card', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final day = DateTime(2027, 1, 3);
    final repository = FakeCumulativeGoalRepository([
      CumulativeGoal(name: 'スクワット', target: 100, startsOn: day),
    ]);
    await tester.pumpWidget(
      GoalTrackerApp(
        habitRepository: FakeDailyHabitRepository(),
        manualRepository: FakeManualGoalRepository(),
        latestRepository: FakeLatestValueRepository(),
        library: FakeGoalLibrary(),
        repository: repository,
        today: () => day,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('目標'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('目標を追加'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('累積'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('開始日 '));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2'));
    await tester.pumpAndSettle();
    final dates = MaterialLocalizations.of(
      tester.element(find.byType(DatePickerDialog)),
    );
    await tester.tap(find.text(dates.okButtonLabel));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), '腕立て伏せ');
    await tester.enterText(find.byType(TextFormField).at(1), '40');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();

    expect(
      (await repository.loadAll()).last.goal.startsOn,
      DateTime.utc(2027, 1, 2),
    );
    await tester.tap(find.text('ホーム'));
    await tester.pumpAndSettle();

    final otherCard = find.ancestor(
      of: find.text('腕立て伏せ'),
      matching: find.byType(Card),
    );
    await tester.tap(
      find.descendant(of: otherCard, matching: find.text('回数を記録')),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '10');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();

    expect(find.text('残り 100 回'), findsOneWidget);
    expect(find.text('残り 30 回'), findsOneWidget);
    await tester.tap(find.text('腕立て伏せ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('残り回数のグラフ'));
    await tester.pumpAndSettle();
    expect(find.text('実績（実線） 残り 30 回'), findsOneWidget);
    expect(find.text('実績（実線） 残り 100 回'), findsNothing);
  });

  testWidgets('shows actual and ideal remaining counts for a dated goal', (
    tester,
  ) async {
    final repository = FakeCumulativeGoalRepository([
      CumulativeGoal(
        name: 'テスト用の目標',
        target: 100,
        startsOn: DateTime(2027, 1, 1),
        endsOn: DateTime(2027, 1, 10),
        contributions: [Contribution(day: DateTime(2027, 1, 2), count: 25)],
      ),
    ]);
    await tester.pumpWidget(
      GoalTrackerApp(
        habitRepository: FakeDailyHabitRepository(),
        manualRepository: FakeManualGoalRepository(),
        latestRepository: FakeLatestValueRepository(),
        library: FakeGoalLibrary(),
        repository: repository,
        today: () => DateTime(2027, 1, 3),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('テスト用の目標'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('残り回数のグラフ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('残り回数のグラフ'));
    await tester.pumpAndSettle();
    expect(find.text('実績（実線） 残り 75 回'), findsOneWidget);
    expect(find.text('理想（破線） 残り 70 回'), findsOneWidget);
  });

  testWidgets('updates the deadline at midnight while the home stays open', (
    tester,
  ) async {
    var now = DateTime(2027, 1, 1, 23, 59, 58);
    final repository = FakeCumulativeGoalRepository([
      CumulativeGoal(
        name: 'テスト用の目標',
        target: 100,
        startsOn: DateTime(2027, 1, 1),
        endsOn: DateTime(2027, 1, 1),
      ),
    ]);
    await tester.pumpWidget(
      GoalTrackerApp(
        habitRepository: FakeDailyHabitRepository(),
        manualRepository: FakeManualGoalRepository(),
        latestRepository: FakeLatestValueRepository(),
        library: FakeGoalLibrary(),
        repository: repository,
        today: () => now,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('回数を記録'), findsOneWidget);
    expect(find.text('目安は1日 100 回'), findsOneWidget);

    now = DateTime(2027, 1, 2);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('現在取り組んでいる目標はありません。'), findsOneWidget);
    expect(find.text('回数を記録'), findsNothing);
    expect(find.text('目安は1日 100 回'), findsNothing);
    expect(find.text('残り 100 回'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'revises a goal and toggles ideal lines without changing actuals',
    (tester) async {
      tester.view.physicalSize = const Size(420, 1100);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final start = DateTime.utc(2027, 1, 1);
      final repository = FakeCumulativeGoalRepository([
        CumulativeGoal(
          name: 'テスト用の目標',
          target: 100,
          startsOn: start,
          endsOn: DateTime.utc(2027, 1, 10),
          contributions: [Contribution(day: start, count: 25)],
        ),
      ]);
      await tester.pumpWidget(
        GoalTrackerApp(
          habitRepository: FakeDailyHabitRepository(),
          manualRepository: FakeManualGoalRepository(),
          latestRepository: FakeLatestValueRepository(),
          library: FakeGoalLibrary(),
          repository: repository,
          today: () => DateTime(2027, 1, 4),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('テスト用の目標'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('目標の操作'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('目標条件を変更'));
      await tester.pumpAndSettle();
      expect(find.text('100'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), '150');
      await tester.tap(find.text('保存'));
      await tester.pumpAndSettle();
      expect(find.text('25 / 150 回'), findsOneWidget);
      await tester.tap(find.text('残り回数のグラフ'));
      await tester.pumpAndSettle();
      final chart = find.byType(LineChart);
      final lines = tester.widget<LineChart>(chart).data.lineBarsData;
      expect(lines, hasLength(2));
      expect(
        find.descendant(
          of: find.byType(CheckboxListTile),
          matching: find.textContaining('期限 2027/1/10'),
        ),
        findsNWidgets(2),
      );
      final previousLabel = find.textContaining('第1版');
      await tester.ensureVisible(previousLabel);
      await tester.pumpAndSettle();
      await tester.tap(previousLabel);
      await tester.pumpAndSettle();
      final shown = tester.widget<LineChart>(chart).data.lineBarsData;
      expect(shown, hasLength(3));
      expect(shown.first.spots, lines.first.spots);
      expect(find.text('実績（実線） 残り 125 回'), findsOneWidget);
    },
  );
}
