import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../data/backup/backup_files.dart';
import '../../domain/app_backup.dart';
import '../../domain/cumulative_goal.dart';
import '../../domain/cumulative_goal_repository.dart';
import '../../domain/daily_habit_repository.dart';
import '../../domain/manual_goal_repository.dart';
import '../../domain/latest_value_repository.dart';
import '../../domain/goal_library.dart';
import '../../domain/goal_journal.dart';
import '../backup/all_backup_screen.dart';
import '../backup/cumulative_backup_screen.dart';
import '../habits/daily_habit_form.dart';
import '../habits/daily_habit_views.dart';
import '../manual/manual_goal_screen.dart';
import '../latest/latest_value_screen.dart';
import '../library/goal_library_view.dart';
import '../journal/goal_journal_screen.dart';
import 'contribution_editor.dart';
import 'cumulative_history_screen.dart';
import 'cumulative_remaining_chart.dart';
import 'goal_setup_dialog.dart';
import 'home_goal_card.dart';

class CumulativeGoalScreen extends StatefulWidget {
  const CumulativeGoalScreen({
    super.key,
    required this.repository,
    required this.habitRepository,
    required this.manualRepository,
    required this.latestRepository,
    required this.library,
    this.journalRepository,
    this.appBackup,
    required this.today,
    required this.backupFiles,
  });

  final CumulativeGoalRepository repository;
  final DailyHabitRepository habitRepository;
  final ManualGoalRepository manualRepository;
  final LatestValueRepository latestRepository;
  final GoalLibrary library;
  final AppBackupRepository? appBackup;
  final GoalJournalRepository? journalRepository;
  final DateTime Function() today;
  final BackupFiles backupFiles;

  @override
  State<CumulativeGoalScreen> createState() => _CumulativeGoalScreenState();
}

class _CumulativeGoalScreenState extends State<CumulativeGoalScreen> {
  late final _goals = ValueNotifier(_loadGoals());
  late final AppLifecycleListener _lifecycle;
  late Timer _midnightTimer;
  late final _referenceDay = ValueNotifier(calendarDay(widget.today()));
  final _savingHabits = <int>{};
  bool _managingGoal = false;
  int _tab = 0;
  late int _year = widget.today().year;

  Future<
    (
      List<SavedCumulativeGoal>,
      List<SavedDailyHabit>,
      List<SavedManualGoal>,
      List<SavedLatestValueGoal>,
      List<GoalListEntry>,
    )
  >
  _loadGoals() => (
    widget.repository.loadAll(),
    widget.habitRepository.loadAll(),
    widget.manualRepository.loadAll(),
    widget.latestRepository.loadAll(),
    widget.library.loadAll(),
  ).wait;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _reload);
    _updateDayAndScheduleRefresh();
  }

  @override
  void dispose() {
    _midnightTimer.cancel();
    _referenceDay.dispose();
    _goals.dispose();
    _lifecycle.dispose();
    super.dispose();
  }

  void _updateDayAndScheduleRefresh() {
    final now = widget.today();
    _referenceDay.value = calendarDay(now);
    final nextMidnight = now.isUtc
        ? DateTime.utc(now.year, now.month, now.day + 1)
        : DateTime(now.year, now.month, now.day + 1);
    _midnightTimer = Timer(
      nextMidnight.difference(now),
      () => setState(_updateDayAndScheduleRefresh),
    );
  }

  void _reload() {
    final pending = _loadGoals();
    _midnightTimer.cancel();
    setState(() {
      _goals.value = pending;
      _updateDayAndScheduleRefresh();
    });
  }

  Future<void> _chooseGoalKind() async {
    final kind = await showDialog<GoalKind>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('どのように達成を判定しますか？'),
        children: [
          for (final kind in GoalKind.values)
            ListTile(
              title: Text(kind.label),
              subtitle: Text(switch (kind) {
                GoalKind.cumulative => '記録の合計で判定する（スクワットを合計1万回）',
                GoalKind.habit => '毎日できたかを記録する（毎日ストレッチ）',
                GoalKind.manual => '自分で達成を決める（英会話や資格）',
                GoalKind.latest => '測定値が基準に届いたかで判定する（体重65 kg以下）',
              }),
              onTap: () => Navigator.pop(context, kind),
            ),
        ],
      ),
    );
    if (!mounted || kind == null) return;
    switch (kind) {
      case GoalKind.cumulative:
        final saved = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (_) => _CumulativeGoalSetup(
            repository: widget.repository,
            today: widget.today,
          ),
        );
        if (mounted && saved == true) _reload();
      case GoalKind.habit:
        await _openHabitForm();
      case GoalKind.manual:
        await _openManualSetup();
      case GoalKind.latest:
        await _openLatestSetup();
    }
  }

  Future<void> _openRevision(SavedCumulativeGoal goal) async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _RevisionForm(
        repository: widget.repository,
        today: widget.today,
        savedGoal: goal,
      ),
    );
    if (mounted && saved == true) _reload();
  }

  Future<void> _record(SavedCumulativeGoal goal) async {
    final day = calendarDay(widget.today());
    final saved = await showContributionEditor(
      context,
      repository: widget.repository,
      savedGoal: goal,
      today: widget.today,
      day: day,
      savedCount: dailyContributionCounts(goal.goal.contributions)[day],
    );
    if (mounted && saved == true) _reload();
  }

  Future<void> _openCumulativeDetail(int goalId) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => ValueListenableBuilder(
          valueListenable: _goals,
          builder: (context, goals, _) => FutureBuilder(
            future: goals,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Scaffold(
                  appBar: AppBar(title: const Text('目標の詳細')),
                  body: _message('目標を読み込めませんでした。', 'やり直す', _reload),
                );
              }
              if (snapshot.connectionState != ConnectionState.done) {
                return Scaffold(
                  appBar: AppBar(title: const Text('目標の詳細')),
                  body: const Center(child: CircularProgressIndicator()),
                );
              }
              final (items, _, _, _, entries) = snapshot.data!;
              final item = items.where((item) => item.id == goalId).firstOrNull;
              final entry = entries
                  .where(
                    (entry) =>
                        entry.key == (kind: GoalKind.cumulative, id: goalId),
                  )
                  .firstOrNull;
              if (item == null) {
                return Scaffold(
                  appBar: AppBar(title: const Text('目標の詳細')),
                  body: const Center(child: Text('目標が見つかりません。')),
                );
              }
              return ValueListenableBuilder(
                valueListenable: _referenceDay,
                builder: (context, today, _) => Scaffold(
                  appBar: AppBar(title: Text(item.goal.name)),
                  body: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          _CumulativeDetail(
                            savedGoal: item,
                            referenceDay: today,
                            closedOn: entry?.closedOn,
                            onRecord: () => _record(item),
                            onHistory: () =>
                                _openHistory(item, closedOn: entry?.closedOn),
                            onRevise: () => _openRevision(item),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _openHistory(
    SavedCumulativeGoal goal, {
    DateTime? closedOn,
  }) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (context) => CumulativeHistoryScreen(
          repository: widget.repository,
          savedGoal: goal,
          closedOn: closedOn,
          today: widget.today,
          referenceDay: _referenceDay,
        ),
      ),
    );
    if (mounted) _reload();
  }

  Future<void> _openHabitForm() async {
    ScaffoldMessenger.of(context).clearSnackBars();
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => DailyHabitForm(
        repository: widget.habitRepository,
        today: widget.today,
      ),
    );
    if (mounted && saved == true) _reload();
  }

  Future<void> _openHabitHistory(
    SavedDailyHabit habit, {
    DateTime? closedOn,
  }) async {
    if (_savingHabits.contains(habit.id)) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (context) => DailyHabitHistoryScreen(
          savedHabit: habit,
          repository: widget.habitRepository,
          today: widget.today,
          referenceDay: _referenceDay,
          closedOn: closedOn,
        ),
      ),
    );
    if (mounted) _reload();
  }

  Future<void> _saveHabit(
    SavedDailyHabit habit,
    DateTime day, {
    required bool? performed,
  }) async {
    if (_savingHabits.contains(habit.id)) return;
    final messenger = ScaffoldMessenger.of(context)..clearSnackBars();
    setState(() => _savingHabits.add(habit.id));
    try {
      await widget.habitRepository.saveCheck(
        habitId: habit.id,
        day: day,
        today: widget.today(),
        performed: performed,
      );
      if (!mounted) return;
      _reload();
      if (performed == true) {
        messenger.showSnackBar(
          SnackBar(
            content: const Text('実施を記録しました。'),
            action: SnackBarAction(
              label: '取り消す',
              onPressed: () =>
                  _saveHabit(habit, day, performed: habit.habit.checks[day]),
            ),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        messenger.showSnackBar(const SnackBar(content: Text('記録を保存できませんでした。')));
      }
    } finally {
      if (mounted) setState(() => _savingHabits.remove(habit.id));
    }
  }

  Future<void> _openBackup({bool legacy = false}) async {
    final appBackup = legacy ? null : widget.appBackup;
    final restored = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => appBackup == null
            ? CumulativeBackupScreen(
                repository: widget.repository,
                files: widget.backupFiles,
              )
            : AllBackupScreen(
                repository: appBackup,
                files: widget.backupFiles,
                now: widget.today,
              ),
      ),
    );
    if (mounted && restored == true) _reload();
  }

  Future<void> _openManualSetup() async {
    final saved = await showManualGoalSetup(
      context,
      widget.manualRepository,
      widget.today,
    );
    if (mounted && saved == true) _reload();
  }

  Future<void> _openManualGoal(
    SavedManualGoal goal, {
    bool readOnly = false,
  }) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => ManualGoalScreen(
          goalId: goal.id,
          readOnly: readOnly,
          repository: widget.manualRepository,
          today: widget.today,
          referenceDay: _referenceDay,
        ),
      ),
    );
    if (mounted) _reload();
  }

  Future<void> _recordManual(SavedManualGoal goal) async {
    final saved = await showManualActivity(
      context,
      goal: goal,
      repository: widget.manualRepository,
      today: widget.today,
    );
    if (mounted && saved == true) _reload();
  }

  Future<void> _openLatestSetup() async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => LatestValueSetup(
        repository: widget.latestRepository,
        today: widget.today,
      ),
    );
    if (mounted && saved == true) _reload();
  }

  Future<void> _openLatestHistory(
    SavedLatestValueGoal goal, {
    bool readOnly = false,
  }) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => LatestValueScreen(
          goalId: goal.id,
          readOnly: readOnly,
          repository: widget.latestRepository,
          today: widget.today,
          referenceDay: _referenceDay,
        ),
      ),
    );
    if (mounted) _reload();
  }

  Future<void> _recordLatest(SavedLatestValueGoal goal) async {
    final saved = await showMeasurement(
      context,
      saved: goal,
      repository: widget.latestRepository,
      today: widget.today,
    );
    if (mounted && saved == true) _reload();
  }

  Future<void> _editLibraryGoal(GoalListEntry entry) async {
    if (_managingGoal) return;
    setState(() => _managingGoal = true);
    try {
      final saved = await showGoalInfoDialog(context, entry, widget.library);
      if (mounted && saved == true) _reload();
    } finally {
      if (mounted) setState(() => _managingGoal = false);
    }
  }

  Future<void> _updateLibraryGoal(
    GoalListEntry entry, {
    required bool deleting,
  }) async {
    if (_managingGoal) return;
    final action = deleting ? '削除する' : '終了する';
    setState(() => _managingGoal = true);
    var message = '変更できませんでした。もう一度お試しください。';
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(deleting ? '目標を削除しますか？' : '目標を終了しますか？'),
          content: Text(
            deleting
                ? '「${entry.name}」と記録${entry.recordCount}件を削除します。'
                : '終了した目標は「目標」タブで振り返れます。',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('キャンセル'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(action),
            ),
          ],
        ),
      );
      if (!mounted || confirmed != true) return;
      if (deleting) {
        if (!await widget.library.delete(
          entry.key,
          expectedRecordCount: entry.recordCount,
        )) {
          message = '記録件数が変わったため、目標を表示し直しました。';
          if (mounted) _goalNotice(message);
        }
      } else {
        await widget.library.close(entry.key, widget.today());
      }
      if (mounted) _reload();
    } on ArgumentError {
      if (mounted) _goalNotice('目標の期間と記録の日付を確認してください。');
    } catch (_) {
      if (mounted) _goalNotice(message);
    } finally {
      if (mounted) setState(() => _managingGoal = false);
    }
  }

  void _goalNotice(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(const ['ホーム', '目標', '設定'][_tab]),
      actions: [
        if (_tab == 1)
          IconButton(
            onPressed: _chooseGoalKind,
            tooltip: '目標を追加',
            icon: const Icon(Icons.add),
          ),
      ],
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _tab,
      onDestinationSelected: (index) => setState(() => _tab = index),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), label: 'ホーム'),
        NavigationDestination(icon: Icon(Icons.flag_outlined), label: '目標'),
        NavigationDestination(icon: Icon(Icons.settings_outlined), label: '設定'),
      ],
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: _tab == 2
            ? ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  ListTile(
                    leading: const Icon(Icons.save_alt),
                    title: const Text('バックアップ'),
                    onTap: _openBackup,
                  ),
                  if (widget.appBackup != null)
                    ListTile(
                      leading: const Icon(Icons.history),
                      title: const Text('累積目標1件のバックアップ'),
                      onTap: () => _openBackup(legacy: true),
                    ),
                ],
              )
            : FutureBuilder(
                future: _goals.value,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const CircularProgressIndicator();
                  }
                  if (snapshot.hasError) {
                    return _message('目標を読み込めませんでした。', 'やり直す', _reload);
                  }
                  final (allGoals, allHabits, allManual, allLatest, catalog) =
                      snapshot.data!;
                  if (_tab == 1) {
                    return GoalLibraryView(
                      entries: catalog,
                      busy: _managingGoal,
                      onEdit: _editLibraryGoal,
                      onEnd: (entry) =>
                          _updateLibraryGoal(entry, deleting: false),
                      onDelete: (entry) =>
                          _updateLibraryGoal(entry, deleting: true),
                      today: widget.today,
                      year: _year,
                      changeYear: (year) => setState(() => _year = year),
                      openCumulativeDetail: _openCumulativeDetail,
                      openJournal: widget.journalRepository == null
                          ? null
                          : (entry) async {
                              await Navigator.push<void>(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => GoalJournalScreen(
                                    goal: entry,
                                    repository: widget.journalRepository!,
                                    today: widget.today,
                                    referenceDay: _referenceDay,
                                  ),
                                ),
                              );
                              if (mounted) _reload();
                            },
                      summary: (entry) {
                        if (entry.key.kind != GoalKind.cumulative) return null;
                        final goal = allGoals
                            .where((goal) => goal.id == entry.key.id)
                            .firstOrNull
                            ?.goal;
                        final today = _referenceDay.value;
                        final end = entry.lastDay;
                        final day = end != null && end.isBefore(today)
                            ? end
                            : today;
                        final progress = goal?.progressOn(day);
                        final revision = goal?.revisionOn(day);
                        return progress == null || revision == null
                            ? null
                            : '通算 ${progress.total} / ${revision.target} 回';
                      },
                      openHistory: (entry) async {
                        final id = entry.key.id;
                        final readOnly = entry.closedOn != null;
                        switch (entry.key.kind) {
                          case GoalKind.cumulative:
                            final goal = allGoals
                                .where((goal) => goal.id == id)
                                .firstOrNull;
                            if (goal != null) {
                              await _openHistory(
                                goal,
                                closedOn: entry.closedOn,
                              );
                            }
                          case GoalKind.habit:
                            final habit = allHabits
                                .where((habit) => habit.id == id)
                                .firstOrNull;
                            if (habit != null) {
                              await _openHabitHistory(
                                habit,
                                closedOn: entry.closedOn,
                              );
                            }
                          case GoalKind.manual:
                            final goal = allManual
                                .where((goal) => goal.id == id)
                                .firstOrNull;
                            if (goal != null) {
                              await _openManualGoal(goal, readOnly: readOnly);
                            }
                          case GoalKind.latest:
                            final goal = allLatest
                                .where((goal) => goal.id == id)
                                .firstOrNull;
                            if (goal != null) {
                              await _openLatestHistory(
                                goal,
                                readOnly: readOnly,
                              );
                            }
                        }
                      },
                    );
                  }
                  final today = _referenceDay.value;
                  final closed = {
                    for (final entry in catalog)
                      if (entry.closedOn != null) entry.key,
                  };

                  bool active(
                    GoalKind kind,
                    int id,
                    DateTime start,
                    DateTime? end,
                  ) =>
                      !closed.contains((kind: kind, id: id)) &&
                      !today.isBefore(start) &&
                      (end == null || !today.isAfter(end));

                  final cards = <({bool daily, bool recorded, Widget card})>[
                    for (final item in allHabits)
                      if (active(
                        GoalKind.habit,
                        item.id,
                        item.habit.startsOn,
                        item.habit.endsOn,
                      ))
                        (
                          daily: true,
                          recorded: item.habit.checks.containsKey(today),
                          card: DailyHabitCard(
                            key: ValueKey((GoalKind.habit, item.id)),
                            habit: item.habit,
                            referenceDay: today,
                            onRecord: _savingHabits.contains(item.id)
                                ? null
                                : () => _saveHabit(
                                    item,
                                    calendarDay(widget.today()),
                                    performed: true,
                                  ),
                            onHistory: _savingHabits.contains(item.id)
                                ? null
                                : () => _openHabitHistory(item),
                          ),
                        ),
                    for (final item in allGoals)
                      if (active(
                        GoalKind.cumulative,
                        item.id,
                        item.goal.startsOn,
                        item.goal.endsOn,
                      ))
                        _homeCumulative(item, today),
                    for (final item in allManual)
                      if (active(
                        GoalKind.manual,
                        item.id,
                        item.goal.startsOn,
                        item.goal.endsOn,
                      ))
                        (
                          daily: false,
                          recorded:
                              item.goal.progressOn(today).latestActivity?.day ==
                              today,
                          card: ManualGoalCard(
                            key: ValueKey((GoalKind.manual, item.id)),
                            goal: item.goal,
                            day: today,
                            onRecord: () => _recordManual(item),
                            onOpen: () => _openManualGoal(item),
                          ),
                        ),
                    for (final item in allLatest)
                      if (active(
                        GoalKind.latest,
                        item.id,
                        item.goal.startsOn,
                        item.goal.endsOn,
                      ))
                        (
                          daily: false,
                          recorded:
                              item.goal.progressOn(today).latest?.day == today,
                          card: LatestValueCard(
                            key: ValueKey((GoalKind.latest, item.id)),
                            goal: item.goal,
                            day: today,
                            onRecord: () => _recordLatest(item),
                            onHistory: () => _openLatestHistory(item),
                          ),
                        ),
                  ];
                  return ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text(
                        MaterialLocalizations.of(context)
                            .formatMediumDate(today),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      if (cards.isEmpty) ...[
                        const SizedBox(height: 16),
                        if (allGoals.isEmpty &&
                            allHabits.isEmpty &&
                            allManual.isEmpty &&
                            allLatest.isEmpty &&
                            catalog.isEmpty) ...[
                          const Text('目標を作って、日々の取り組みを記録しましょう。'),
                          const SizedBox(height: 12),
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: FilledButton(
                              onPressed: _chooseGoalKind,
                              child: const Text('最初の目標を作る'),
                            ),
                          ),
                        ] else
                          const Text('現在取り組んでいる目標はありません。'),
                      ],
                      for (final (daily, title) in [
                        (true, '今日やること'),
                        (false, '任意の記録'),
                      ])
                        if (cards.any((item) => item.daily == daily)) ...[
                          Padding(
                            padding: const EdgeInsets.only(top: 16, bottom: 8),
                            child: Text(
                              title,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                          for (final recorded in [false, true])
                            for (final item in cards)
                              if (item.daily == daily &&
                                  item.recorded == recorded)
                                Padding(
                                  key: item.card.key,
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: item.card,
                                ),
                        ],
                    ],
                  );
                },
              ),
      ),
    ),
  );

  ({bool daily, bool recorded, Widget card}) _homeCumulative(
    SavedCumulativeGoal item,
    DateTime today,
  ) {
    final goal = item.goal;
    final progress = goal.progressOn(today)!;
    final revision = goal.revisionOn(today)!;
    final recorded = goal.contributions.any((entry) => entry.day == today);
    final daily = (progress.dailyPace ?? 0) > 0;
    return (
      daily: daily,
      recorded: recorded,
      card: HomeGoalCard(
        key: ValueKey((GoalKind.cumulative, item.id)),
        name: goal.name,
        kind: '累積目標',
        status: recorded ? '記録済み' : '未記録',
        primary: daily,
        action: recorded ? '回数を編集' : '回数を記録',
        onOpen: () => _openCumulativeDetail(item.id),
        onRecord: () => _record(item),
        summary: _CumulativeSummary(progress: progress, revision: revision),
      ),
    );
  }

  Widget _message(String text, String action, VoidCallback onPressed) =>
      ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(20),
        children: [
          Text(text, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Center(
            child: FilledButton(onPressed: onPressed, child: Text(action)),
          ),
        ],
      );
}

class _CumulativeDetail extends StatelessWidget {
  const _CumulativeDetail({
    required this.savedGoal,
    required this.referenceDay,
    required this.closedOn,
    required this.onRecord,
    required this.onHistory,
    required this.onRevise,
  });

  final SavedCumulativeGoal savedGoal;
  final DateTime referenceDay;
  final DateTime? closedOn;
  final VoidCallback onRecord;
  final VoidCallback onHistory;
  final VoidCallback onRevise;

  @override
  Widget build(BuildContext context) {
    final goal = savedGoal.goal;
    final cutoff = closedOn ?? goal.endsOn;
    final day = cutoff != null && cutoff.isBefore(referenceDay)
        ? cutoff
        : referenceDay;
    final progress = goal.progressOn(day);
    final revision = goal.revisionOn(day);
    final canRecord =
        closedOn == null && day == referenceDay && progress != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (closedOn != null) const Text('終了済み'),
        if (progress != null && revision != null)
          _CumulativeSummary(
            progress: progress,
            revision: revision,
            showPace: canRecord,
          )
        else
          const Text('目標の開始前です。'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            if (canRecord)
              FilledButton(
                onPressed: onRecord,
                child: Text(
                  goal.contributions.any((entry) => entry.day == referenceDay)
                      ? '回数を編集'
                      : '回数を記録',
                ),
              ),
            TextButton(onPressed: onHistory, child: const Text('記録履歴')),
            if (closedOn == null && goal.canReviseOn(referenceDay))
              TextButton(onPressed: onRevise, child: const Text('目標条件を変更')),
          ],
        ),
        if (progress != null)
          ExpansionTile(
            key: PageStorageKey(savedGoal.id),
            title: const Text('残り回数のグラフ'),
            tilePadding: EdgeInsets.zero,
            children: [
              CumulativeRemainingChart(
                key: const PageStorageKey('ideal-line-visibility'),
                goal: goal,
                referenceDay: day,
              ),
            ],
          ),
      ],
    );
  }
}

class _CumulativeSummary extends StatelessWidget {
  const _CumulativeSummary({
    required this.progress,
    required this.revision,
    this.showPace = true,
  });

  final CumulativeProgress progress;
  final CumulativeRevision revision;
  final bool showPace;

  @override
  Widget build(BuildContext context) {
    final percent = '${(progress.ratio * 100).toStringAsFixed(1)}%';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              '${progress.total} / ${revision.target} 回',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text('達成率 $percent'),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: progress.ratio.clamp(0, 1).toDouble(),
          semanticsLabel: '達成率',
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 12,
          children: [
            Text('残り ${progress.remaining} 回'),
            if (revision.endsOn case final deadline?)
              Text(
                '期限 ${MaterialLocalizations.of(context).formatMediumDate(deadline)}',
              ),
            if (showPace && (progress.dailyPace ?? 0) > 0)
              Text('目安は1日 ${progress.dailyPace} 回'),
            if (progress.remaining == 0) const Text('達成しました'),
          ],
        ),
      ],
    );
  }
}

class _CumulativeGoalSetup extends StatefulWidget {
  const _CumulativeGoalSetup({required this.repository, required this.today});

  final CumulativeGoalRepository repository;
  final DateTime Function() today;

  @override
  State<_CumulativeGoalSetup> createState() => _CumulativeGoalSetupState();
}

class _CumulativeGoalSetupState extends State<_CumulativeGoalSetup> {
  final _count = TextEditingController();

  @override
  void dispose() {
    _count.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GoalSetupDialog(
    title: '累積目標を作る',
    today: widget.today,
    fields: [
      TextFormField(
        controller: _count,
        decoration: const InputDecoration(labelText: '目標回数', suffixText: '回'),
        keyboardType: TextInputType.number,
        validator: (text) => validateCount(text, minimum: 1),
      ),
    ],
    save: (name, start, end) async {
      await widget.repository.create(
        CumulativeGoal(
          name: name,
          target: int.parse(_count.text),
          startsOn: start,
          endsOn: end,
        ),
      );
    },
  );
}

class _RevisionForm extends StatefulWidget {
  const _RevisionForm({
    required this.repository,
    required this.today,
    required this.savedGoal,
  });

  final CumulativeGoalRepository repository;
  final DateTime Function() today;
  final SavedCumulativeGoal savedGoal;

  @override
  State<_RevisionForm> createState() => _RevisionFormState();
}

class _RevisionFormState extends State<_RevisionForm> {
  final _form = GlobalKey<FormState>();
  late final _count = TextEditingController(
    text: widget.savedGoal.goal.target.toString(),
  );
  late DateTime? _deadline = widget.savedGoal.goal.endsOn;
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _count.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final firstDay = calendarDay(widget.today());
    final first = DateTime(firstDay.year, firstDay.month, firstDay.day);
    final deadline = _deadline;
    final last = DateTime(first.year + 20, 12, 31);
    final chosen = await showDatePicker(
      context: context,
      initialDate: deadline == null || calendarDay(deadline).isBefore(firstDay)
          ? first
          : deadline,
      firstDate: first,
      lastDate: deadline != null && deadline.isAfter(last) ? deadline : last,
    );
    if (mounted && chosen != null) setState(() => _deadline = chosen);
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    final count = int.parse(_count.text);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.repository.revise(
        goalId: widget.savedGoal.id,
        target: count,
        endsOn: _deadline,
        today: widget.today(),
      );
    } on ArgumentError {
      _showError('期間内に変更し、期限は今日以降で記録が収まる日を選んでください。');
      return;
    } catch (_) {
      _showError('保存できませんでした。もう一度お試しください。');
      return;
    }
    if (mounted) Navigator.of(context).pop(true);
  }

  void _showError(String message) {
    if (!mounted) return;
    setState(() {
      _saving = false;
      _error = message;
    });
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: AlertDialog(
      scrollable: true,
      title: const Text('目標条件を変更'),
      content: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.savedGoal.goal.name),
            const SizedBox(height: 12),
            TextFormField(
              controller: _count,
              enabled: !_saving,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: '目標回数',
                suffixText: '回',
              ),
              keyboardType: TextInputType.number,
              validator: (text) => validateCount(text, minimum: 1),
            ),
            Wrap(
              children: [
                TextButton(
                  onPressed: _saving ? null : _pickDeadline,
                  child: Text(
                    _deadline == null
                        ? '期限を設定（任意）'
                        : MaterialLocalizations.of(context)
                              .formatMediumDate(_deadline!),
                  ),
                ),
                if (_deadline != null)
                  TextButton(
                    onPressed: _saving
                        ? null
                        : () => setState(() => _deadline = null),
                    child: const Text('期限なしにする'),
                  ),
              ],
            ),
            if (_error case final error?)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  error,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('キャンセル'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? '保存中…' : '保存'),
        ),
      ],
    ),
  );
}
