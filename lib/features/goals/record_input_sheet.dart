import 'package:material_ui/material_ui.dart';

Future<bool?> showRecordInputSheet(
  BuildContext context,
  WidgetBuilder builder,
) => showModalBottomSheet<bool>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  isDismissible: false,
  enableDrag: false,
  builder: builder,
);

class RecordInputSheet extends StatelessWidget {
  const RecordInputSheet({
    super.key,
    required this.title,
    required this.content,
    required this.save,
    required this.cancel,
    this.delete,
  });

  final String title;
  final Widget content;
  final Widget save;
  final Widget cancel;
  final Widget? delete;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Flexible(child: SingleChildScrollView(child: content)),
            const SizedBox(height: 8),
            save,
            OverflowBar(children: [?delete, cancel]),
          ],
        ),
      ),
    ),
  );
}
