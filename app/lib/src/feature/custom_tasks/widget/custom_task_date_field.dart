import 'package:material_ui/material_ui.dart';

/// {@template custom_task_date_field}
/// Dialog field whose value is picked in another dialog and can be removed.
/// {@endtemplate}
class CustomTaskDateField extends StatelessWidget {
  /// {@macro custom_task_date_field}
  const CustomTaskDateField({
    required this.label,
    required this.value,
    required this.emptyText,
    required this.removeTooltip,
    required this.onPick,
    required this.onRemove,
    super.key,
  });

  final String label;

  /// Formatted value; `null` when nothing is picked.
  final String? value;

  /// Shown without a value.
  final String emptyText;
  final String removeTooltip;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onPick,
    child: InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: value == null
            ? const Icon(Icons.event)
            : IconButton(onPressed: onRemove, icon: const Icon(Icons.close), tooltip: removeTooltip),
      ),
      child: Text(value ?? emptyText),
    ),
  );
}
