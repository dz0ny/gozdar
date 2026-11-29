import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../models/map_location.dart';
import 'sheet_parts.dart';

/// Name of the next sečnja mark: "Smreka 3" with a species, else "Drevo 3".
/// [existing] is the number of marks already on that parcel.
String nextSecnjaName({
  String? species,
  required int existing,
  required AppLocalizations l10n,
}) {
  final n = existing + 1;
  return species == null ? l10n.secnjaDefaultName(n) : '$species $n';
}

/// Bottom panel of the sečnja marking mode. The user aims the crosshair at a
/// tree and taps Označi. The species chip stays selected for the next tree.
/// Swiping the panel up shows the trees already marked on the parcel.
class SecnjaMarkingPanel extends StatefulWidget {
  final String title;

  /// KO line of the parcel under the crosshair, shown before the count.
  final String? place;
  final int count;
  final List<String> species;
  final String? selectedSpecies;

  /// Gets the tapped species, or null when the user taps the selected chip.
  final ValueChanged<String?> onSpeciesSelected;
  final VoidCallback onAddSpecies;

  /// Null disables the undo tile.
  final VoidCallback? onUndo;
  final VoidCallback onMark;
  final VoidCallback onLocate;
  final VoidCallback onFinish;

  /// Sends the parcel's trees to the logger. Null hides the button, e.g.
  /// outside a parcel or before the first tree.
  final VoidCallback? onShare;

  /// Trees marked on the parcel under the crosshair, newest first.
  final List<MapLocation> marks;

  /// Shows a tree on the map (the crosshair moves onto it).
  final ValueChanged<MapLocation>? onShowMark;

  /// Removes a tree from the list.
  final ValueChanged<MapLocation>? onDeleteMark;

  const SecnjaMarkingPanel({
    super.key,
    required this.title,
    this.place,
    required this.count,
    required this.species,
    required this.selectedSpecies,
    required this.onSpeciesSelected,
    required this.onAddSpecies,
    required this.onUndo,
    required this.onMark,
    required this.onLocate,
    required this.onFinish,
    this.onShare,
    this.marks = const [],
    this.onShowMark,
    this.onDeleteMark,
  });

  @override
  State<SecnjaMarkingPanel> createState() => _SecnjaMarkingPanelState();
}

class _SecnjaMarkingPanelState extends State<SecnjaMarkingPanel> {
  bool _expanded = false;

  void _onDragEnd(DragEndDetails d) {
    final v = d.primaryVelocity ?? 0;
    if (v < -100 && !_expanded) setState(() => _expanded = true);
    if (v > 100 && _expanded) setState(() => _expanded = false);
  }

  Widget _markList(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final marks = widget.marks;
    if (marks.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(
          l10n.secnjaListEmpty,
          textAlign: TextAlign.center,
          style: TextStyle(color: cs.onSurfaceVariant),
        ),
      );
    }
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.35,
      ),
      child: ListView.builder(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        itemCount: marks.length,
        itemBuilder: (context, i) {
          final m = marks[i];
          return ListTile(
            dense: true,
            visualDensity: VisualDensity.compact,
            contentPadding: const EdgeInsets.only(left: 8),
            leading: CircleAvatar(
              radius: 16,
              backgroundColor: Colors.deepOrange.withValues(alpha: 0.2),
              child: const Icon(
                Icons.carpenter,
                color: Colors.deepOrange,
                size: 18,
              ),
            ),
            title: Text(m.name),
            onTap: widget.onShowMark == null
                ? null
                : () {
                    setState(() => _expanded = false);
                    widget.onShowMark!(m);
                  },
            trailing: widget.onDeleteMark == null
                ? null
                : IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: l10n.commonDelete,
                    color: cs.onSurfaceVariant,
                    onPressed: () => widget.onDeleteMark!(m),
                  ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final cs = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    return Material(
      elevation: 8,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      color: cs.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _expanded = !_expanded),
                onVerticalDragEnd: _onDragEnd,
                child: const SheetHandle(),
              ),
              GestureDetector(
                onVerticalDragEnd: _onDragEnd,
                child: SheetHeader(
                  icon: Icons.carpenter,
                  color: Colors.deepOrange,
                  title: w.title,
                  subtitle: [
                    ?w.place,
                    l10n.secnjaMarkedCount(w.count),
                  ].join(' · '),
                  onBack: w.onFinish,
                ),
              ),
              if (w.onShare != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: FilledButton.icon(
                    onPressed: w.onShare,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.deepOrange,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.ios_share, size: 18),
                    label: Text(l10n.secnjaShareShort),
                  ),
                ),
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                alignment: Alignment.topCenter,
                child: _expanded ? _markList(context) : const SizedBox.shrink(),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final s in w.species)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(s),
                          selected: s == w.selectedSpecies,
                          selectedColor: Colors.deepOrange.withValues(
                            alpha: 0.25,
                          ),
                          onSelected: (_) => w.onSpeciesSelected(
                            s == w.selectedSpecies ? null : s,
                          ),
                        ),
                      ),
                    // "+ tree", not a word: "Dodaj" next to the species
                    // read like adding a tree, not a species.
                    ActionChip(
                      tooltip: l10n.speciesAddTooltip,
                      label: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add, size: 18),
                          Icon(Icons.park_outlined, size: 18),
                        ],
                      ),
                      onPressed: w.onAddSpecies,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              SheetTileRow([
                SheetTile(
                  icon: Icons.undo,
                  label: l10n.mapTabUndo,
                  color: cs.onSurfaceVariant,
                  onTap: w.onUndo,
                ),
                SheetTile(
                  icon: Icons.check,
                  label: l10n.secnjaFinish,
                  color: Colors.green.shade400,
                  onTap: w.onFinish,
                ),
                SheetTile(
                  icon: Icons.carpenter,
                  label: l10n.secnjaMarkAction,
                  color: Colors.deepOrange,
                  onTap: w.onMark,
                ),
                SheetTile(
                  icon: Icons.my_location,
                  label: l10n.secnjaHere,
                  color: cs.onSurfaceVariant,
                  onTap: w.onLocate,
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
