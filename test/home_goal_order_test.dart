import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tracker/app/goal_tracker_app.dart';
import 'package:goal_tracker/domain/cumulative_goal.dart';
import 'package:goal_tracker/domain/daily_habit.dart';
import 'package:goal_tracker/domain/manual_goal.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_cumulative_goal_repository.dart';
import 'support/fake_daily_habit_repository.dart';
import 'support/fake_goal_library.dart';
import 'support/fake_latest_value_repository.dart';
import 'support/fake_manual_goal_repository.dart';

void main() {
  testWidgets(
    'groups active goals and puts unrecorded goals first within each section',
    (tester) async {
      tester.view.physicalSize = const Size(420, 1100);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final today = DateTime.utc(2027, 1, 3);
      final start = DateTime.utc(2027, 1, 1);
      final manual = FakeManualGoalRepository();
      await manual.create(ManualGoal(name: '必要に応じた活動', startsOn: start));
      await tester.pumpWidget(
        GoalTrackerApp(
          repository: FakeCumulativeGoalRepository([
            CumulativeGoal(
              name: '日々の回数',
              target: 100,
              startsOn: start,
              endsOn: DateTime.utc(2027, 1, 8),
            ),
            CumulativeGoal(
              name: '期限なしの回数',
              target: 100,
              startsOn: start,
              contributions: [Contribution(day: today, count: 5)],
            ),
            CumulativeGoal(
              name: '開始前の目標',
              target: 100,
              startsOn: DateTime.utc(2027, 2, 1),
            ),
          ]),
          habitRepository: FakeDailyHabitRepository([
            DailyHabit(
              name: 'チェック済みの習慣',
              startsOn: start,
              checks: {today: false},
            ),
          ]),
          manualRepository: manual,
          latestRepository: FakeLatestValueRepository(),
          library: FakeGoalLibrary(),
          today: () => today,
        ),
      );
      await tester.pumpAndSettle();

      double y(String text) => tester.getTopLeft(find.text(text)).dy;
      expect(y('今日やること'), lessThan(y('日々の回数')));
      expect(y('日々の回数'), lessThan(y('チェック済みの習慣')));
      expect(find.text('今日 未実施'), findsOneWidget);
      expect(y('任意の記録'), lessThan(y('必要に応じた活動')));
      expect(y('必要に応じた活動'), lessThan(y('期限なしの回数')));
      expect(find.text('開始前の目標'), findsNothing);
      expect(find.text('最初の目標を作る'), findsNothing);
      expect(find.text('残り回数のグラフ'), findsNothing);
    },
  );
}
