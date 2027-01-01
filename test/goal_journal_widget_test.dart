import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tracker/domain/goal_journal.dart';
import 'package:goal_tracker/domain/goal_library.dart';
import 'package:goal_tracker/features/journal/goal_journal_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  GoalListEntry goal(DateTime startsOn, {DateTime? closedOn}) => GoalListEntry(
    key: (kind: GoalKind.habit, id: 1),
    name: '架空の目標',
    startsOn: startsOn,
    endsOn: null,
    closedOn: closedOn,
    description: null,
    reason: null,
    recordCount: 0,
  );

  Future<void> open(
    WidgetTester tester,
    GoalListEntry entry,
    _JournalFixture repo,
    ValueNotifier<DateTime> referenceDay,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ja'),
        supportedLocales: const [Locale('ja')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: GoalJournalScreen(
          goal: entry,
          repository: repo,
          today: () => referenceDay.value,
          referenceDay: referenceDay,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('saves a number and false check together with a note', (
    tester,
  ) async {
    final now = DateTime.utc(2027, 1, 3);
    final repo = _JournalFixture();
    final day = ValueNotifier(now);
    addTearDown(day.dispose);
    await open(tester, goal(now), repo, day);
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
    expect(find.textContaining('架空の計測 0 kg'), findsOneWidget);
  });

  testWidgets(
    'clears the last check by editing and rejects a new empty entry',
    (tester) async {
      final now = DateTime.utc(2027, 1, 3);
      final day = ValueNotifier(now);
      addTearDown(day.dispose);
      final repo = _JournalFixture()
        ..entries.add(
          JournalEntry(
            id: 1,
            day: now,
            note: null,
            values: {2: const JournalCheck(true)},
          ),
        );
      await open(tester, goal(now), repo, day);
      await tester.tap(find.text('架空の確認 実施'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('実施'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('未記録').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('保存'));
      await tester.pumpAndSettle();
      expect(find.text('記録を編集'), findsNothing);
      expect(repo.entries, isEmpty);

      await tester.tap(find.text('記録を追加'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('保存'));
      await tester.pumpAndSettle();
      expect(find.text('項目かメモを入力してください。'), findsOneWidget);
      expect(repo.entries, isEmpty);
    },
  );

  testWidgets('shows add at the start date without reopening journal', (
    tester,
  ) async {
    final start = DateTime.utc(2027, 1, 9);
    final day = ValueNotifier(DateTime.utc(2027, 1, 8));
    addTearDown(day.dispose);
    await open(tester, goal(start), _JournalFixture(), day);
    expect(find.text('記録を追加'), findsNothing);
    day.value = start;
    await tester.pumpAndSettle();
    expect(find.text('記録を追加'), findsOneWidget);
  });

  for (final closed in [false, true]) {
    testWidgets('journal edit limits match the guide, closed=$closed', (
      tester,
    ) async {
      final now = DateTime.utc(2027, 1, 9);
      final start = DateTime.utc(2027, 1, 1);
      final day = ValueNotifier(now);
      addTearDown(day.dispose);
      final repo = _JournalFixture()
        ..entries.addAll([
          JournalEntry(
            id: 2,
            day: DateTime.utc(2027, 1, 2),
            note: '7日前',
            values: {},
          ),
          JournalEntry(id: 1, day: start, note: '8日前', values: {}),
        ]);
      await open(tester, goal(start, closedOn: closed ? now : null), repo, day);
      final old = tester.widget<ListTile>(
        find.widgetWithText(ListTile, 'メモ 8日前'),
      );
      final recent = tester.widget<ListTile>(
        find.widgetWithText(ListTile, 'メモ 7日前'),
      );
      expect(old.onTap, isNull);
      expect(recent.onTap, closed ? isNull : isNotNull);
    });
  }
}

class _JournalFixture implements GoalJournalRepository {
  final entries = <JournalEntry>[];

  @override
  Future<Journal> load(GoalKey goal) async => (
    fields: const [
      JournalField(
        id: 1,
        label: '架空の計測',
        kind: JournalFieldKind.number,
        unit: 'kg',
        retiredOn: null,
      ),
      JournalField(
        id: 2,
        label: '架空の確認',
        kind: JournalFieldKind.check,
        unit: null,
        retiredOn: null,
      ),
    ],
    entries: entries,
  );

  @override
  Future<void> save(
    GoalKey goal, {
    required DateTime day,
    required DateTime now,
    required String note,
    required Map<int, JournalValue> values,
    int? entryId,
  }) async {
    if (entryId != null) {
      entries.removeWhere((entry) => entry.id == entryId);
      if (note.isEmpty && values.isEmpty) return;
    }
    entries.add(
      JournalEntry(id: entryId ?? 1, day: day, note: note, values: values),
    );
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
