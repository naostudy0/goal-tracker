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
    this.onAdditional,
  });

  final String title;
  final Widget content;
  final Widget save;
  final Widget cancel;
  final Widget? delete;
  final VoidCallback? onAdditional;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: LayoutBuilder(
          builder: (context, constraints) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  primary: false,
                  padding: const EdgeInsets.only(top: 16, bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      content,
                      if (onAdditional case final open?)
                        ExpansionTile(
                          title: const Text('追加記録（任意）'),
                          tilePadding: EdgeInsets.zero,
                          children: [
                            TextButton(
                              onPressed: open,
                              child: const Text('追加記録を開く'),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
              // Wrapped actions can scroll on short screens with large text.
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: constraints.maxHeight * 2 / 3,
                ),
                child: SingleChildScrollView(
                  primary: false,
                  child: OverflowBar(
                    alignment: MainAxisAlignment.end,
                    overflowAlignment: OverflowBarAlignment.end,
                    spacing: 8,
                    children: [?delete, cancel, save],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
