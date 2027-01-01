import 'package:material_ui/material_ui.dart';

class HomeGoalCard extends StatelessWidget {
  const HomeGoalCard({
    super.key,
    required this.name,
    required this.onOpen,
    required this.summary,
    required this.action,
    required this.onRecord,
    this.onAddJournal,
    this.kind,
    this.status,
    this.primary = false,
  });

  final String name;
  final String? kind;
  final String? status;
  final VoidCallback onOpen;
  final Widget summary;
  final String action;
  final VoidCallback? onRecord;
  final VoidCallback? onAddJournal;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (kind != null || status != null)
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 8,
                runSpacing: 4,
                children: [
                  if (kind case final label?)
                    Text(label, style: theme.textTheme.labelMedium),
                  if (status case final label?)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.secondaryContainer,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        child: Text(label, style: theme.textTheme.labelMedium),
                      ),
                    ),
                ],
              ),
            TextButton(
              onPressed: onOpen,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                minimumSize: const Size(0, 48),
                alignment: AlignmentDirectional.centerStart,
                foregroundColor: colors.onSurface,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(name, style: theme.textTheme.titleMedium),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
            summary,
            if (onRecord != null || onAddJournal != null) ...[
              const SizedBox(height: 4),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 4,
                children: [
                  if (onAddJournal case final add?)
                    TextButton(onPressed: add, child: const Text('追加記録を入力')),
                  if (onRecord != null)
                    primary
                        ? FilledButton(onPressed: onRecord, child: Text(action))
                        : FilledButton.tonal(
                            onPressed: onRecord,
                            child: Text(action),
                          ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
