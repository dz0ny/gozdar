import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../utils/text_fit.dart';

/// Totals over the parcel list: four columns, or one line per total when the
/// text is enlarged.
class ForestSummaryCard extends StatelessWidget {
  final String area;
  final String parcels;
  final String trees;
  final String cut;
  final EdgeInsetsGeometry margin;

  const ForestSummaryCard({
    super.key,
    required this.area,
    required this.parcels,
    required this.trees,
    required this.cut,
    this.margin = const EdgeInsets.fromLTRB(16, 16, 16, 4),
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final roomy = needsRoomyLayout(context);
    final items = [
      (Icons.park, area, l10n.forestSummaryArea),
      (Icons.grid_view, parcels, l10n.forestSummaryParcels),
      (Icons.nature, trees, l10n.forestSummaryTrees),
      (Icons.inventory, cut, l10n.forestSummaryCut),
    ];
    return Card(
      margin: margin,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: roomy
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (icon, value, label) in items)
                    _line(context, icon, value, label),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  for (final (icon, value, label) in items)
                    _column(context, icon, value, label),
                ],
              ),
      ),
    );
  }

  Widget _column(
    BuildContext context,
    IconData icon,
    String value,
    String label,
  ) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(icon, size: 20, color: Colors.grey[400]),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[400]),
        ),
      ],
    );
  }

  Widget _line(
    BuildContext context,
    IconData icon,
    String value,
    String label,
  ) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 24, color: Colors.grey[400]),
          const SizedBox(width: 12),
          Expanded(
            // The value drops under its label when they don't fit one line.
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[400],
                  ),
                ),
                Text(
                  value,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
