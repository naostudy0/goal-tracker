import 'dart:async';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tracker/app/goal_tracker_app.dart';
import 'package:goal_tracker/domain/cumulative_goal.dart';
import 'package:goal_tracker/domain/cumulative_goal_repository.dart';
import 'package:goal_tracker/domain/goal_library.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_goal_library.dart';
import 'support/fake_cumulative_goal_repository.dart';
import 'support/fake_daily_habit_repository.dart';
import 'support/fake_manual_goal_repository.dart';
import 'support/fake_latest_value_repository.dart';

void main() {
  for (final resume in [false, true]) {
    testWidgets(
      resume
          ? 'shows add on the start day after resuming history'
          : 'shows add at midnight with history open',
      (tester) async {
        var now = DateTime.utc(2027, 1, 1, 23, 59, 30);
        final start = DateTime.utc(2027, 1, 2);
        final repository = FakeCumulativeGoalRepository([
          CumulativeGoal(name: 'テスト用の目標', target: 100, startsOn: start),
        ]);
        await tester.pumpWidget(
          GoalTrackerApp(
            habitRepository: FakeDailyHabitRepository(),
            manualRepository: FakeManualGoalRepository(),
            latestRepository: FakeLatestValueRepository(),
            repository: repository,
            library: FakeGoalLibrary([
              GoalListEntry(
                key: (kind: GoalKind.cumulative, id: 1),
                name: 'テスト用の目標',
                startsOn: start,
                endsOn: null,
                closedOn: null,
                description: null,
                reason: null,
                recordCount: 0,
              ),
            ]),
            today: () => now,
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('目標'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('テスト用の目標'));
        await tester.pumpAndSettle();
        final dates = MaterialLocalizations.of(
          tester.element(find.text('記録カレンダー')),
        );
        final startLabel = dates.formatFullDate(start);
        final cell = find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              (widget.properties.label ?? '').startsWith('$startLabel、'),
        );
        expect(tester.widget<Semantics>(cell).properties.onTap, isNull);

        if (resume) {
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.inactive,
          );
          now = start;
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.resumed,
          );
        } else {
          now = start;
          await tester.pump(const Duration(seconds: 30));
        }
        await tester.pumpAndSettle();

        expect(find.text('記録カレンダー'), findsOneWidget);
        expect(tester.widget<Semantics>(cell).properties.onTap, isNotNull);
        await tester.tap(cell);
        await tester.pumpAndSettle();
        expect(find.text('記録を追加'), findsOneWidget);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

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
    final graph = find.text('残り回数のグラフ');
    await tester.ensureVisible(graph);
    await tester.tap(graph);
    await tester.pumpAndSettle();
    expect(find.text('実績（実線） 残り 93 回'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('残り 93 回'), findsOneWidget);
  });

  testWidgets('moves a legacy daily total without changing its value', (
    tester,
  ) async {
    final first = DateTime.utc(2027, 1, 1);
    final today = DateTime.utc(2027, 1, 3);
    final repository = FakeCumulativeGoalRepository([
      CumulativeGoal(
        name: '架空の累積目標',
        target: 100,
        startsOn: first,
        contributions: [
          Contribution(day: first, count: 600000000),
          Contribution(day: first, count: 600000000),
        ],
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
    await tester.tap(find.text('架空の累積目標'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('記録カレンダー'));
    await tester.ensureVisible(find.text('1200000000 回'));
    await tester.tap(find.text('1200000000 回'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, '1200000000'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.edit_calendar_outlined));
    await tester.pumpAndSettle();
    final picker = find.byType(DatePickerDialog);
    await tester.tap(find.descendant(of: picker, matching: find.text('2')));
    await tester.pumpAndSettle();
    final labels = MaterialLocalizations.of(tester.element(picker));
    await tester.tap(find.text(labels.okButtonLabel));
    await tester.pumpAndSettle();
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();

    expect(find.text('記録を編集'), findsNothing);
    expect(await repository.loadDailyCounts(1), {
      DateTime.utc(2027, 1, 2): 1200000000,
    });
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

  testWidgets('aligns history icons in the large-text date list', (
    tester,
  ) async {
    final recordedDay = DateTime.utc(2027, 1, 1);
    final today = DateTime.utc(2027, 1, 2);
    final futureDay = DateTime.utc(2027, 1, 3);
    const largeCount = 987654321;
    await tester.pumpWidget(
      GoalTrackerApp(
        repository: FakeCumulativeGoalRepository([
          CumulativeGoal(
            name: '練習回数',
            target: 999999999,
            startsOn: recordedDay,
            contributions: [Contribution(day: recordedDay, count: largeCount)],
          ),
        ]),
        habitRepository: FakeDailyHabitRepository(),
        manualRepository: FakeManualGoalRepository(),
        latestRepository: FakeLatestValueRepository(),
        library: FakeGoalLibrary(),
        today: () => today,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('練習回数'));
    await tester.pumpAndSettle();
    final history = find.text('記録カレンダー');
    await tester.ensureVisible(history);
    await tester.pumpAndSettle();

    final view = tester.view;
    view.devicePixelRatio = 1;
    view.physicalSize = const Size(320, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(view.resetDevicePixelRatio);
    addTearDown(view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();

    final dates = MaterialLocalizations.of(tester.element(history));
    Finder iconOn(DateTime day, IconData icon) {
      final date = dates.formatFullDate(day);
      return find.descendant(
        of: find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              (widget.properties.label ?? '').startsWith('$date、'),
        ),
        matching: find.byIcon(icon),
      );
    }

    final count = find.text('$largeCount 回');
    await tester.ensureVisible(count);
    await tester.pumpAndSettle();
    final recorded = iconOn(recordedDay, Icons.check);
    final unrecorded = iconOn(today, Icons.add);
    final unavailable = iconOn(futureDay, Icons.remove);
    expect(tester.getCenter(recorded).dx, tester.getCenter(unrecorded).dx);
    expect(tester.getCenter(recorded).dx, tester.getCenter(unavailable).dx);
    expect(count.hitTestable(), findsOneWidget);
    expect(
      tester.getRect(count).right,
      lessThan(tester.getRect(recorded).left),
    );
  });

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
    final view = tester.view;
    view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(view.resetViewInsets);
    await tester.pumpAndSettle();
    final save = find.widgetWithText(FilledButton, '保存');
    expect(save.hitTestable(), findsOneWidget);
    final keyboardTop =
        (view.physicalSize.height - view.viewInsets.bottom) /
        view.devicePixelRatio;
    expect(tester.getRect(save).bottom, lessThanOrEqualTo(keyboardTop));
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

  testWidgets('waits for fresh counts in the cumulative goal detail', (
    tester,
  ) async {
    final today = DateTime.utc(2027, 1, 3);
    final repository = _ReloadableCumulativeRepository([
      CumulativeGoal(
        name: 'スクワット',
        target: 100,
        startsOn: today,
        contributions: [Contribution(day: today, count: 25)],
      ),
    ]);
    await tester.pumpWidget(
      GoalTrackerApp(
        repository: repository,
        habitRepository: FakeDailyHabitRepository(),
        manualRepository: FakeManualGoalRepository(),
        latestRepository: FakeLatestValueRepository(),
        library: FakeGoalLibrary(),
        today: () => today,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('スクワット'));
    await tester.pumpAndSettle();
    final edit = find.text('回数を編集');
    await tester.tap(edit);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '35');
    final pending = Completer<void>();
    repository.pending = pending;
    await tester.tap(find.text('保存'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(edit, findsNothing);
    pending.complete();
    await tester.pumpAndSettle();
    await tester.tap(edit);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, '35'), findsOneWidget);
  });

  testWidgets('edits a count with the keyboard open in landscape', (
    tester,
  ) async {
    final today = DateTime.utc(2027, 1, 3);
    final repository = FakeCumulativeGoalRepository([
      CumulativeGoal(
        name: 'スクワット',
        target: 100,
        startsOn: today,
        contributions: [Contribution(day: today, count: 25)],
      ),
    ]);
    await tester.pumpWidget(
      GoalTrackerApp(
        repository: repository,
        habitRepository: FakeDailyHabitRepository(),
        manualRepository: FakeManualGoalRepository(),
        latestRepository: FakeLatestValueRepository(),
        library: FakeGoalLibrary(),
        today: () => today,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('回数を編集'));
    await tester.pumpAndSettle();

    final view = tester.view;
    view.devicePixelRatio = 2;
    view.physicalSize = const Size(1600, 720);
    view.viewInsets = const FakeViewPadding(bottom: 440);
    addTearDown(view.resetDevicePixelRatio);
    addTearDown(view.resetPhysicalSize);
    addTearDown(view.resetViewInsets);
    await tester.pumpAndSettle();

    final input = find.byType(TextFormField);
    await tester.ensureVisible(input);
    await tester.pumpAndSettle();
    final keyboardTop =
        (view.physicalSize.height - view.viewInsets.bottom) /
        view.devicePixelRatio;
    final save = find.widgetWithText(FilledButton, '保存');
    for (final control in [
      input,
      find.widgetWithText(TextButton, '削除'),
      find.widgetWithText(TextButton, 'キャンセル'),
      save,
    ]) {
      expect(control.hitTestable(), findsOneWidget);
      expect(tester.getRect(control).bottom, lessThanOrEqualTo(keyboardTop));
    }
    await tester.enterText(input, '35');
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(await repository.loadDailyCounts(1), {today: 35});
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
    final start = DateTime.utc(2027, 1, 1);
    final repository = FakeCumulativeGoalRepository([
      CumulativeGoal(
        name: 'テスト用の目標',
        target: 100,
        startsOn: start,
        endsOn: start,
      ).revise(target: 120, endsOn: start, today: start),
    ]);
    await tester.pumpWidget(
      GoalTrackerApp(
        habitRepository: FakeDailyHabitRepository(),
        manualRepository: FakeManualGoalRepository(),
        latestRepository: FakeLatestValueRepository(),
        library: FakeGoalLibrary([
          GoalListEntry(
            key: (kind: GoalKind.cumulative, id: 1),
            name: 'テスト用の目標',
            startsOn: start,
            endsOn: start,
            closedOn: null,
            description: null,
            reason: null,
            recordCount: 0,
          ),
        ]),
        repository: repository,
        today: () => now,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('回数を記録'), findsOneWidget);
    expect(find.text('目安は1日 120 回'), findsOneWidget);

    now = DateTime(2027, 1, 2);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('現在取り組んでいる目標はありません。'), findsOneWidget);
    expect(find.text('回数を記録'), findsNothing);
    expect(find.text('目安は1日 120 回'), findsNothing);
    expect(find.text('テスト用の目標'), findsNothing);
    await tester.tap(find.text('目標'));
    await tester.pumpAndSettle();
    expect(find.text('期限を過ぎました。'), findsOneWidget);
    await tester.tap(find.text('テスト用の目標'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('残り回数のグラフ'), 200);
    await tester.tap(find.text('残り回数のグラフ'));
    await tester.pumpAndSettle();
    expect(find.text('実績（実線） 残り 120 回'), findsOneWidget);
    expect(find.text('目標条件の履歴'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'keeps the chosen ideal lines when saving a contribution reloads the home',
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

      final currentLabel = find.textContaining('第2版');
      await tester.ensureVisible(currentLabel);
      await tester.tap(currentLabel);
      await tester.pumpAndSettle();

      final record = find.text('回数を記録');
      await tester.ensureVisible(record);
      await tester.pumpAndSettle();
      await tester.tap(record);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), '10');
      await tester.tap(find.text('保存'));
      await tester.pumpAndSettle();

      final rebuilt = tester.widget<LineChart>(chart).data.lineBarsData;
      expect(rebuilt, hasLength(2));
      expect(rebuilt.last.spots.first.y, 100);
      expect(find.text('実績（実線） 残り 115 回'), findsOneWidget);
    },
  );
}

class _ReloadableCumulativeRepository extends FakeCumulativeGoalRepository {
  _ReloadableCumulativeRepository(super.goals);

  Completer<void>? pending;

  @override
  Future<List<SavedCumulativeGoal>> loadAll() async {
    await pending?.future;
    return super.loadAll();
  }
}
