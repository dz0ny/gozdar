import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../services/road_service.dart';
import '../utils/formats.dart';
import 'sheet_parts.dart';

/// Details of a public road from the infrastructure cadastre: category,
/// number, register description, length, manager and source.
class RoadDetailsSheet extends StatelessWidget {
  const RoadDetailsSheet({super.key, required this.road, this.onClose});

  final Road road;

  /// Closes the sheet (the back button); pops the route when null.
  final VoidCallback? onClose;

  /// The open sheet, so a new road replaces it.
  static PersistentBottomSheetController? _open;

  /// Opens the sheet; completes when it closes. A non-modal sheet like the
  /// long-press menu: the map behind stays pannable and the highlighted road
  /// in plain view.
  static Future<void> show(BuildContext context, Road road) async {
    _open?.close();
    late final PersistentBottomSheetController controller;
    controller = Scaffold.of(context).showBottomSheet(
      showDragHandle: false,
      (ctx) => MediaQuery.removePadding(
        context: ctx,
        removeBottom: true,
        child: RoadDetailsSheet(road: road, onClose: () => controller.close()),
      ),
    );
    _open = controller;
    await controller.closed;
    if (identical(_open, controller)) _open = null;
  }

  /// "Javna pot", from the register's "javna pot".
  static String categoryLabel(String? category) {
    final c = category?.trim() ?? '';
    if (c.isEmpty) return '';
    return c[0].toUpperCase() + c.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final category = categoryLabel(road.category);
    final number = road.number;
    final title = category.isEmpty
        ? (number ?? l10n.mapwMenuRoad)
        : number == null
        ? category
        : '$category $number';
    final descriptions = road.distinct((s) => s.description);
    final managers = road.distinct((s) => s.managerName);
    final regions = road.distinct((s) => s.region);
    final addresses = road.distinct((s) => s.managerAddress);
    final sources = road.distinct(
      (s) => [s.source, s.sourceDate].whereType<String>().join(', '),
    );
    final length = road.lengthM;
    final sections = road.sections.length;

    Widget row(IconData icon, String label, List<String> values) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 22, color: cs.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  for (final v in values)
                    Text(v, style: theme.textTheme.bodyLarge),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(4, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetHandle(),
            SheetHeader(
              onBack: onClose,
              icon: road.isForest ? Icons.forest : Icons.add_road,
              title: title,
              subtitle: descriptions.isEmpty ? null : descriptions.first,
            ),
            Padding(
              padding: const EdgeInsets.only(left: 12, top: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (number != null)
                    row(Icons.tag, l10n.roadNumber(number), [
                      if (category.isNotEmpty) category,
                    ]),
                  if (length != null)
                    row(Icons.straighten, l10n.roadLength, [
                      sections > 1
                          ? '${Fmt.distance(length)} · '
                                '${l10n.roadSections('$sections')}'
                          : Fmt.distance(length),
                    ]),
                  if (descriptions.length > 1)
                    row(Icons.notes, l10n.mapwMenuRoad, descriptions),
                  if (regions.isNotEmpty)
                    row(Icons.forest, l10n.roadRegion, regions),
                  if (managers.isNotEmpty)
                    row(Icons.account_balance, l10n.roadManager, [
                      ...managers,
                      ...addresses,
                    ]),
                  if (sources.isNotEmpty)
                    row(Icons.history_edu, l10n.roadSource, [
                      ...sources,
                      if (!road.isForest) l10n.roadRegister,
                    ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
