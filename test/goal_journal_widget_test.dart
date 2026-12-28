import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tracker/domain/goal_journal.dart';
import 'package:goal_tracker/domain/goal_library.dart';
import 'package:goal_tracker/features/journal/goal_journal_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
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
    expect(find.textContaining('架空の計測 0 kg'), findsOneWidget);
  });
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
  }) async =>
      entries.add(JournalEntry(id: 1, day: day, note: note, values: values));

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
