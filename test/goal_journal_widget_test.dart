import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tracker/app/goal_tracker_app.dart';
import 'package:goal_tracker/domain/goal_journal.dart';
import 'package:goal_tracker/domain/goal_library.dart';
import 'package:goal_tracker/domain/manual_goal.dart';
import 'package:goal_tracker/features/journal/goal_journal_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_cumulative_goal_repository.dart';
import 'support/fake_daily_habit_repository.dart';
import 'support/fake_goal_library.dart';
import 'support/fake_latest_value_repository.dart';
import 'support/fake_manual_goal_repository.dart';

void main() {
  testWidgets(
    'opens the configured journal input directly from its home card',
    (tester) async {
      final today = DateTime.utc(2027, 1, 3);
      final first = DateTime.utc(2027, 1, 1);
      final last = DateTime.utc(2027, 12, 31);
      const english = '英語で10分間会話できるようになる';
      const studyNote = '自己紹介の言い回しを復習した。';
      final manual = FakeManualGoalRepository();
      final entries = <GoalListEntry>[];
      for (final name in [english, '追加項目のない目標']) {
        final id = await manual.create(
          ManualGoal(name: name, startsOn: first, endsOn: last),
        );
        entries.add(
          GoalListEntry(
            key: (kind: GoalKind.manual, id: id),
            name: name,
            startsOn: first,
            endsOn: last,
            closedOn: null,
            description: null,
            reason: null,
            recordCount: 0,
          ),
        );
      }
      final journal = _JournalFixture(
        fields: const [
          JournalField(
            id: 1,
            label: '学習内容',
            kind: JournalFieldKind.text,
            unit: null,
            retiredOn: null,
          ),
        ],
      );
      await tester.pumpWidget(
        GoalTrackerApp(
          repository: FakeCumulativeGoalRepository(),
          habitRepository: FakeDailyHabitRepository(),
          manualRepository: manual,
          latestRepository: FakeLatestValueRepository(),
          library: FakeGoalLibrary(entries),
          journalRepository: journal,
          today: () => today,
        ),
      );
      await tester.pumpAndSettle();

      final action = find.text('追加記録を入力');
      final configuredCard = find.ancestor(
        of: find.text(english),
        matching: find.byType(Card),
      );
      expect(action, findsOneWidget);
      expect(
        find.descendant(of: configuredCard, matching: action),
        findsOneWidget,
      );
      await tester.tap(action);
      await tester.pumpAndSettle();
      expect(find.text('活動の履歴'), findsNothing);
      expect(find.widgetWithText(AppBar, '追加記録'), findsNothing);
      expect(find.text('学習内容'), findsOneWidget);
      expect(find.text('学習時間'), findsNothing);
      expect(find.text('会話時間'), findsNothing);
      final value = find.widgetWithText(TextFormField, '学習内容');
      await tester.enterText(value, studyNote);
      await tester.tap(find.text('保存'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(AppBar, 'ホーム'), findsOneWidget);
      expect(find.byType(TextFormField), findsNothing);
      expect(journal.savedGoal, entries.first.key);
      expect(journal.entries.single.day, today);
      expect(
        (journal.entries.single.values[1]! as JournalText).text,
        studyNote,
      );
      expect(
        (await manual.load(entries.first.key.id)).goal.activities,
        isEmpty,
      );
    },
  );

  testWidgets('saves a number and false check together with a note', (
    tester,
  ) async {
    final now = DateTime.utc(2027, 1, 3);
    final repo = _JournalFixture();
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ja'),
        supportedLocales: const [Locale('ja')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: GoalJournalScreen(
          goal: GoalListEntry(
            key: (kind: GoalKind.manual, id: 1),
            name: '架空の目標',
            startsOn: now,
            endsOn: null,
            closedOn: null,
            description: null,
            reason: null,
            recordCount: 0,
          ),
          repository: repo,
          today: () => now,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, '追加記録'), findsOneWidget);
    expect(find.text('追加記録はまだありません。'), findsOneWidget);
    await tester.tap(find.text('記録を追加'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '0');
    await tester.tap(find.text('未記録'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('未実施').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, '入力例');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();

    final entry = repo.entries.single;
    expect((entry.values[1]! as JournalAmount).amount, 0);
    expect((entry.values[2]! as JournalCheck).checked, isFalse);
    expect(entry.note, '入力例');
    expect(find.textContaining('架空の計測 0 回'), findsOneWidget);
  });
}

class _JournalFixture implements GoalJournalRepository {
  _JournalFixture({this.fields = _defaultFields});

  final List<JournalField> fields;
  final entries = <JournalEntry>[];
  GoalKey? savedGoal;
  static const configured = (kind: GoalKind.manual, id: 1);
  static const _defaultFields = [
    JournalField(
      id: 1,
      label: '架空の計測',
      kind: JournalFieldKind.number,
      unit: '回',
      retiredOn: null,
    ),
    JournalField(
      id: 2,
      label: '架空の確認',
      kind: JournalFieldKind.check,
      unit: null,
      retiredOn: null,
    ),
  ];

  @override
  Future<Journal> load(GoalKey goal) async => (
    fields: goal == configured ? fields : const <JournalField>[],
    entries: entries,
  );

  @override
  Future<Map<GoalKey, List<JournalField>>> loadActiveFields() async => {
    configured: fields,
  };

  @override
  Future<void> save(
    GoalKey goal, {
    required DateTime day,
    required DateTime now,
    required String note,
    required Map<int, JournalValue> values,
    int? entryId,
  }) async {
    savedGoal = goal;
    entries.add(JournalEntry(id: 1, day: day, note: note, values: values));
  }

  @override
  Future<void> addField(
    GoalKey goal, {
    required String label,
    required JournalFieldKind kind,
    required String unit,
  }) => throw UnsupportedError('This fixture contains preconfigured fields.');

  @override
  Future<void> retireField(GoalKey goal, int fieldId, DateTime today) =>
      throw UnsupportedError('This fixture contains preconfigured fields.');

  @override
  Future<void> delete(GoalKey goal, int entryId, DateTime today) =>
      throw UnsupportedError('This fixture only tests saving.');
}
