import 'package:material_ui/material_ui.dart';
import 'package:ui/src/const/ark_font.dart';

/// {@template ark_segmented_field}
/// Choice of one number from a few, each visible as a button.
/// {@endtemplate}
class ArkSegmentedField extends StatelessWidget {
  /// {@macro ark_segmented_field}
  const ArkSegmentedField({
    required this.label,
    required this.values,
    required this.value,
    required this.onChanged,
    super.key,
  });

  /// Field name.
  final String label;

  /// Values to choose from.
  final List<int> values;

  /// Chosen value.
  final int value;

  /// Called with the tapped value.
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: TextStyle(
          fontFamily: arkFontFamily,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontSize: 12,
          letterSpacing: 1,
        ),
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          for (final (index, item) in values.indexed) ...[
            if (index > 0) const SizedBox(width: 8),
            Expanded(
              child: _Segment(value: item, isSelected: item == value, onTap: () => onChanged(item)),
            ),
          ],
        ],
      ),
    ],
  );
}

class _Segment extends StatelessWidget {
  const _Segment({required this.value, required this.isSelected, required this.onTap});

  final int value;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: isSelected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: isSelected ? colors.primary : colors.surfaceContainerLow,
        shape: RoundedRectangleBorder(side: BorderSide(color: isSelected ? colors.primary : colors.outlineVariant)),
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 48,
            child: Center(
              child: Text(
                '$value',
                style: TextStyle(
                  fontFamily: arkFontFamily,
                  color: isSelected ? colors.onPrimary : colors.onSurface,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
