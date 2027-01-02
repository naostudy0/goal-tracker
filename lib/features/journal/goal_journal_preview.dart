import 'package:material_ui/material_ui.dart';

import '../../domain/goal_journal.dart';
import '../../domain/goal_library.dart';

class GoalJournalPreview extends StatefulWidget {
  const GoalJournalPreview({
    super.key,
    required this.goal,
    required this.repository,
    required this.onOpen,
  });

  final GoalKey goal;
  final GoalJournalRepository repository;
  final VoidCallback onOpen;

  @override
  State<GoalJournalPreview> createState() => _GoalJournalPreviewState();
}

class _GoalJournalPreviewState extends State<GoalJournalPreview> {
  late final _entries = widget.repository.load(widget.goal);

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _entries,
    builder: (context, snapshot) {
      final journal = snapshot.data;
      final recent = journal?.entries.firstOrNull;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (recent != null && journal != null) ...[
            Text(
              MaterialLocalizations.of(context).formatMediumDate(recent.day),
            ),
            for (final field in journal.fields)
              if (recent.values[field.id] case final value?)
                Text('${field.label} ${field.display(value)}'),
            if (recent.note case final note?) Text(note),
          ] else if (snapshot.connectionState == ConnectionState.waiting)
            const Center(child: CircularProgressIndicator()),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: widget.onOpen,
              child: const Text('追加記録を開く'),
            ),
          ),
        ],
      );
    },
  );
}
