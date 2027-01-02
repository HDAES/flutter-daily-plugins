import 'package:flutter/material.dart';

class SheetChoice<T extends Object> {
  const SheetChoice(this.value, this.label);
  final T value;
  final String label;
}

/// Returns the selected value, or null when the sheet is dismissed.
Future<T?> showChoiceSheet<T extends Object>(
  BuildContext context, {
  required String title,
  required List<SheetChoice<T>> choices,
  T? selected,
  bool isDismissible = true,
  bool enableDrag = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    showDragHandle: enableDrag,
    builder: (sheetContext) => SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.65,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(title,
                    style: Theme.of(sheetContext).textTheme.titleLarge),
              ),
              for (var i = 0; i < choices.length; i++)
                Semantics(
                  identifier: 'sheet-choice-$i',
                  child: ListTile(
                    title: Text(choices[i].label),
                    selected: choices[i].value == selected,
                    trailing: choices[i].value == selected
                        ? const Icon(Icons.check)
                        : null,
                    onTap: () => Navigator.pop<T>(
                      sheetContext, choices[i].value,
                    ),
                  ),
                ),
              Semantics(
                identifier: 'sheet-cancel',
                child: TextButton(
                  onPressed: () => Navigator.pop<T>(sheetContext),
                  child: const Text('Cancel'),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
