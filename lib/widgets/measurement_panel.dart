import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../utils/text_fit.dart';
import 'sheet_parts.dart';

/// Panel docked at the bottom of the map while measuring a distance or an
/// area: the result so far, its unit and the actions for the point under the
/// crosshair.
class MeasurementPanel extends StatelessWidget {
  final bool isArea;
  final String hint;
  final String value;
  final List<String> units;
  final int selectedUnit;
  final ValueChanged<int> onUnitSelected;
  final VoidCallback onBack;

  /// Null disables the tile.
  final VoidCallback? onUndo;
  final VoidCallback? onAddPoint;
  final VoidCallback? onFinish;

  const MeasurementPanel({
    super.key,
    required this.isArea,
    required this.hint,
    required this.value,
    required this.units,
    required this.selectedUnit,
    required this.onUnitSelected,
    required this.onBack,
    required this.onUndo,
    required this.onAddPoint,
    required this.onFinish,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l10n = context.l10n;
    final roomy = needsRoomyLayout(context);
    final title = isArea ? l10n.mapTabMeasureArea : l10n.mapTabMeasureDistance;
    // Already large at the normal text size. Enlarged, it takes the largest
    // style that keeps the number and its unit on one line; the smallest one
    // is still bigger than the usual size by then.
    Widget valueText(double width) {
      final styles = [
        theme.textTheme.headlineMedium,
        if (roomy) ...[theme.textTheme.titleLarge, theme.textTheme.titleMedium],
      ].map((s) => s?.copyWith(color: cs.primary, fontWeight: FontWeight.w700));
      return Text(
        value,
        style: styles.firstWhere(
          (s) => textFits(context, value, style: s, width: width),
          orElse: () => styles.last,
        ),
      );
    }

    final unitSelector = SegmentedButton<int>(
      showSelectedIcon: false,
      segments: [
        for (final (i, unit) in units.indexed)
          ButtonSegment(value: i, label: Text(unit)),
      ],
      selected: {selectedUnit},
      onSelectionChanged: (s) => onUnitSelected(s.first),
    );
    return CrosshairPanel(
      mainTile: 1,
      tiles: [
        SheetTile(
          icon: Icons.undo,
          label: l10n.mapTabUndo,
          color: cs.onSurfaceVariant,
          onTap: onUndo,
        ),
        // Main action: add the point under the crosshair.
        SheetTile(
          icon: Icons.add_location_alt,
          label: l10n.mapTabAddPoint,
          color: cs.primary,
          onTap: onAddPoint,
        ),
        SheetTile(
          icon: Icons.check,
          label: l10n.mapTabFinish,
          color: Colors.green.shade300,
          onTap: onFinish,
        ),
      ],
      children: [
        const SheetHandle(),
        if (roomy) ...[
          // The result takes the title's place, next to the way back, so
          // both are seen without scrolling.
          Row(
            children: [
              IconButton(
                tooltip: l10n.commonBack,
                icon: const Icon(Icons.arrow_back),
                onPressed: onBack,
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) =>
                      valueText(constraints.maxWidth),
                ),
              ),
            ],
          ),
          Align(alignment: Alignment.centerLeft, child: unitSelector),
          const SizedBox(height: 8),
          Text(title, style: theme.textTheme.titleMedium),
          Text(
            hint,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
        ] else ...[
          SheetHeader(
            // Same icons and tints as the Merjenje tiles.
            icon: isArea ? Icons.square_foot : Icons.route,
            color: isArea ? Colors.deepPurple.shade200 : Colors.teal.shade300,
            title: title,
            subtitle: hint,
            onBack: onBack,
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                Expanded(child: valueText(double.infinity)),
                unitSelector,
              ],
            ),
          ),
        ],
      ],
    );
  }
}
