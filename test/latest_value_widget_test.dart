import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tracker/app/goal_tracker_app.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_goal_library.dart';
import 'support/fake_cumulative_goal_repository.dart';
import 'support/fake_daily_habit_repository.dart';
import 'support/fake_latest_value_repository.dart';
import 'support/fake_manual_goal_repository.dart';

void main() {
  testWidgets('shows latest value and previous achievement on the same card', (
    tester,
  ) async {
    await tester.pumpWidget(
      GoalTrackerApp(
        repository: FakeCumulativeGoalRepository(),
        habitRepository: FakeDailyHabitRepository(),
        manualRepository: FakeManualGoalRepository(),
        latestRepository: FakeLatestValueRepository(),
        library: FakeGoalLibrary(),
        today: () => DateTime.utc(2027, 1, 3),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('最初の目標を作る'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('最新値'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '架空の体重目標');
    await tester.enterText(fields.at(1), '65');
    await tester.enterText(fields.at(2), 'kg');
    await tester.ensureVisible(find.text('保存'));
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(find.text('未測定'), findsOneWidget);
    for (final value in ['64.9', '66']) {
      await tester.tap(find.text('測定値を記録'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), value);
      await tester.tap(find.text('保存'));
      await tester.pumpAndSettle();
    }
    expect(find.textContaining('現在 66 kg'), findsOneWidget);
    expect(find.textContaining('達成済み'), findsOneWidget);
  });
}
