import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tracker/app/goal_tracker_app.dart';
import 'package:goal_tracker/domain/manual_goal.dart';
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
          ? 'shows manual actions on the start day after resuming'
          : 'shows manual actions at midnight with history open',
      (tester) async {
        var now = DateTime.utc(2027, 1, 3, 23, 59, 30);
        final startsOn = DateTime.utc(2027, 1, 4);
        final repository = FakeManualGoalRepository();
        await repository.create(
          ManualGoal(name: '架空の手動目標', startsOn: startsOn),
        );
        await tester.pumpWidget(
          GoalTrackerApp(
            repository: FakeCumulativeGoalRepository(),
            habitRepository: FakeDailyHabitRepository(),
            manualRepository: repository,
            latestRepository: FakeLatestValueRepository(),
            library: FakeGoalLibrary([
              GoalListEntry(
                key: (kind: GoalKind.manual, id: 1),
                name: '架空の手動目標',
                startsOn: startsOn,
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
        await tester.tap(find.text('架空の手動目標'));
        await tester.pumpAndSettle();
        expect(find.text('活動を記録'), findsNothing);
        expect(find.text('達成日を指定'), findsNothing);

        if (resume) {
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.inactive,
          );
          now = startsOn;
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.resumed,
          );
        } else {
          now = startsOn;
          await tester.pump(const Duration(seconds: 30));
        }
        await tester.pumpAndSettle();
        expect(find.text('活動を記録'), findsOneWidget);
        expect(find.text('達成日を指定'), findsOneWidget);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await tester.tap(find.text('架空の手動目標'));
        await tester.pumpAndSettle();
        expect(find.text('活動を記録'), findsOneWidget);
        expect(find.text('達成日を指定'), findsOneWidget);
      },
    );
  }

  testWidgets('records activity and separately marks and clears achievement', (
    tester,
  ) async {
    final repository = FakeManualGoalRepository();
    await tester.pumpWidget(
      GoalTrackerApp(
        repository: FakeCumulativeGoalRepository(),
        habitRepository: FakeDailyHabitRepository(),
        manualRepository: repository,
        latestRepository: FakeLatestValueRepository(),
        library: FakeGoalLibrary(),
        today: () => DateTime.utc(2027, 1, 3),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('最初の目標を作る'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('手動達成'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '英語で会話する');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('活動を記録'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), '60');
    await tester.enterText(find.byType(TextFormField).at(1), '10');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(find.text('未達成'), findsOneWidget);
    await tester.tap(find.text('英語で会話する'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('達成日を指定'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(find.textContaining('達成済み'), findsOneWidget);
    await tester.tap(find.text('達成を取り消す'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '達成を取り消す'));
    await tester.pumpAndSettle();
    expect(find.text('未達成'), findsOneWidget);
    final goal = (await repository.loadAll()).single.goal;
    expect(goal.activities.single.studyMinutes, 60);
    expect(goal.activities.single.conversationMinutes, 10);
  });
}
