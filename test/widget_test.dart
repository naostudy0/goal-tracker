import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tracker/app/goal_tracker_app.dart';
import 'package:goal_tracker/domain/cumulative_goal.dart';
import 'package:goal_tracker/domain/cumulative_goal_repository.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('creates a goal and records today’s contribution', (
    tester,
  ) async {
    await tester.pumpWidget(
      GoalTrackerApp(
        repository: _FakeRepository(),
        today: () => DateTime(2027, 1, 1),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('最初の目標を作る'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'スクワット');
    await tester.enterText(find.byType(TextFormField).at(1), '100');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();

    expect(find.text('残り 100 回'), findsOneWidget);
    await tester.tap(find.text('今日の回数を記録'));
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
    await tester.tap(find.text('残り回数のグラフ'));
    await tester.pumpAndSettle();
    expect(find.text('実績（実線） 残り 75 回'), findsOneWidget);
    expect(find.textContaining('理想（破線）'), findsNothing);
  });

  testWidgets('shows actual and ideal remaining counts for a dated goal', (
    tester,
  ) async {
    final repository = _FakeRepository()
      ..goal = CumulativeGoal(
        name: 'テスト用の目標',
        target: 100,
        startsOn: DateTime(2027, 1, 1),
        endsOn: DateTime(2027, 1, 10),
        contributions: [Contribution(day: DateTime(2027, 1, 2), count: 25)],
      );
    await tester.pumpWidget(
      GoalTrackerApp(repository: repository, today: () => DateTime(2027, 1, 3)),
    );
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
    final repository = _FakeRepository()
      ..goal = CumulativeGoal(
        name: 'テスト用の目標',
        target: 100,
        startsOn: DateTime(2027, 1, 1),
        endsOn: DateTime(2027, 1, 1),
      );
    await tester.pumpWidget(
      GoalTrackerApp(repository: repository, today: () => now),
    );
    await tester.pumpAndSettle();
    expect(find.text('今日の回数を記録'), findsOneWidget);
    expect(find.text('目安は1日 100 回'), findsOneWidget);

    now = DateTime(2027, 1, 2);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('期限を過ぎました。'), findsOneWidget);
    expect(find.text('今日の回数を記録'), findsNothing);
    expect(find.text('目安は1日 100 回'), findsNothing);
    expect(find.text('残り 100 回'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

class _FakeRepository implements CumulativeGoalRepository {
  CumulativeGoal? goal;

  @override
  Future<CumulativeGoal?> load() async => goal;

  @override
  Future<void> create(CumulativeGoal value) async => goal = value;

  @override
  Future<void> record({required int count, required DateTime today}) async {
    final current = goal!;
    goal = CumulativeGoal(
      name: current.name,
      target: current.target,
      startsOn: current.startsOn,
      endsOn: current.endsOn,
      contributions: [
        ...current.contributions,
        current.newContribution(count: count, today: today),
      ],
    );
  }
}
