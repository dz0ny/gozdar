import 'package:material_ui/material_ui.dart';
import 'package:latlong2/latlong.dart';

import '../models/log_entry.dart';
import '../models/map_location.dart';
import '../l10n/l10n.dart';
import '../services/secnja_share_flow.dart';
import '../utils/formats.dart';
import 'map_dialogs.dart';

/// Card displaying logs within a parcel
class ParcelLogsCard extends StatelessWidget {
  final List<LogEntry> logs;
  final double totalVolume;
  final Function(LatLng point, String name) onNavigateToPoint;

  const ParcelLogsCard({
    super.key,
    required this.logs,
    required this.totalVolume,
    required this.onNavigateToPoint,
  });

  @override
  Widget build(BuildContext context) {
    if (logs.isEmpty) return const SizedBox.shrink();

    final divider = Divider(
      height: 1,
      color: Theme.of(context).colorScheme.outlineVariant,
    );
    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.inventory_2, color: Color(0xFFD4A574)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.l10n.parcelLogsCardTitle(logs.length),
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  Fmt.m3(totalVolume),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFD4A574),
                  ),
                ),
              ],
            ),
          ),
          divider,
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: logs.length > 5 ? 5 : logs.length,
            separatorBuilder: (context, index) => divider,
            itemBuilder: (context, index) {
              final log = logs[index];
              return ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD4A574).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.circle,
                    color: Color(0xFFD4A574),
                    size: 20,
                  ),
                ),
                title: Text(
                  Fmt.m3(log.volume, 4),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Row(
                  children: [
                    if (log.diameter != null && log.length != null)
                      Text(
                        'Ø ${Fmt.num(log.diameter!, 0)} cm × ${Fmt.num(log.length!, 1)} m',
                        style: TextStyle(fontSize: 12, color: Colors.grey[400]),
                      )
                    else
                      Text(
                        context.l10n.parcelManualEntry,
                        style: TextStyle(fontSize: 12, color: Colors.grey[400]),
                      ),
                    if (log.hasLocation) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.gps_fixed,
                              size: 12,
                              color: Colors.green[300],
                            ),
                            const SizedBox(width: 3),
                            Text(
                              'GPS',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.green[300],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
                trailing: log.hasLocation
                    ? IconButton(
                        icon: const Icon(Icons.navigation, color: Colors.blue),
                        tooltip: context.l10n.parcelNavigate,
                        onPressed: () => onNavigateToPoint(
                          LatLng(log.latitude!, log.longitude!),
                          context.l10n.parcelLogName(log.id),
                        ),
                      )
                    : null,
              );
            },
          ),
          if (logs.length > 5)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Center(
                child: Text(
                  context.l10n.parcelMoreLogs(logs.length - 5),
                  style: TextStyle(color: Colors.grey[400], fontSize: 12),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Card displaying locations within a parcel
class ParcelLocationsCard extends StatelessWidget {
  final List<MapLocation> locations;
  final Function(LatLng point, String name) onNavigateToPoint;

  const ParcelLocationsCard({
    super.key,
    required this.locations,
    required this.onNavigateToPoint,
  });

  @override
  Widget build(BuildContext context) {
    if (locations.isEmpty) return const SizedBox.shrink();

    final divider = Divider(
      height: 1,
      color: Theme.of(context).colorScheme.outlineVariant,
    );
    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.location_on, color: Colors.orange),
                const SizedBox(width: 8),
                Text(
                  context.l10n.parcelSavedPointsTitle(locations.length),
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          divider,
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: locations.length,
            separatorBuilder: (context, index) => divider,
            itemBuilder: (context, index) {
              final location = locations[index];
              return ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.place,
                    color: Colors.orange,
                    size: 20,
                  ),
                ),
                title: Text(location.name),
                subtitle: Text(
                  '${location.latitude.toStringAsFixed(5)}, ${location.longitude.toStringAsFixed(5)}',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    color: Colors.grey[400],
                  ),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.navigation, color: Colors.blue),
                  tooltip: context.l10n.parcelNavigate,
                  onPressed: () => onNavigateToPoint(
                    LatLng(location.latitude, location.longitude),
                    location.name,
                  ),
                ),
                onTap: () => onNavigateToPoint(
                  LatLng(location.latitude, location.longitude),
                  location.name,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Card displaying trees marked for cutting within a parcel
class ParcelSecnjaCard extends StatefulWidget {
  final List<MapLocation> secnja;
  final Function(LatLng point, String name) onNavigateToPoint;
  final SecnjaShareState shareState;
  final DateTime? expiresAt;

  /// The list these trees came from is withdrawn or expired.
  final bool importWithdrawn;
  final VoidCallback onShare;
  final VoidCallback onRevoke;

  /// True while a share or revoke runs. Disables the buttons.
  final bool busy;

  /// Starts navigation to a tree from its arrow. Null makes the arrow show
  /// the tree on the map, like a tap on the row.
  final void Function(LatLng point, String name)? onStartNavigation;

  /// Deletes a tree after a swipe to the left and a confirm. Returns true
  /// when it is gone. Null turns swiping off.
  final Future<bool> Function(MapLocation mark)? onDelete;

  /// Adds the marked trees to Posekano and clears the list. Null hides it.
  final VoidCallback? onMoveToCut;

  /// Opens the map to mark trees on this parcel. When set, the card shows
  /// even without marks, so the owner finds the feature before using it.
  final VoidCallback? onMark;

  const ParcelSecnjaCard({
    super.key,
    required this.secnja,
    required this.onNavigateToPoint,
    this.shareState = SecnjaShareState.notShared,
    this.expiresAt,
    this.importWithdrawn = false,
    required this.onShare,
    required this.onRevoke,
    this.busy = false,
    this.onDelete,
    this.onStartNavigation,
    this.onMark,
    this.onMoveToCut,
  });

  @override
  State<ParcelSecnjaCard> createState() => _ParcelSecnjaCardState();
}

class _ParcelSecnjaCardState extends State<ParcelSecnjaCard> {
  // A swiped row must leave the list at once, or Dismissible fails.
  final _removed = <int>{};

  SecnjaShareState get shareState => widget.shareState;
  void Function(LatLng point, String name) get onNavigateToPoint =>
      widget.onNavigateToPoint;

  @override
  void didUpdateWidget(ParcelSecnjaCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.secnja != widget.secnja) _removed.clear();
  }

  Widget _swipeable(MapLocation mark, Widget child) {
    final delete = widget.onDelete;
    if (delete == null) return child;
    return Dismissible(
      key: ValueKey('secnja_${mark.id}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        final confirmed = await MapDialogs.showDeleteLocationDialog(
          context: context,
          location: mark,
        );
        return confirmed && await delete(mark);
      },
      onDismissed: (_) => setState(() => _removed.add(mark.id)),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Colors.red,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final secnja = widget.secnja
        .where((m) => !_removed.contains(m.id))
        .toList();
    final shared = shareState != SecnjaShareState.notShared;
    // A shared parcel keeps its card without marks, so the link can be revoked.
    if (secnja.isEmpty && !shared) {
      final mark = widget.onMark;
      return mark == null ? const SizedBox.shrink() : _emptyCard(context, mark);
    }

    final divider = Divider(
      height: 1,
      color: Theme.of(context).colorScheme.outlineVariant,
    );
    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.carpenter, color: Colors.deepOrange),
                const SizedBox(width: 8),
                Text(
                  context.l10n.parcelSecnjaTitle(secnja.length),
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          divider,
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: secnja.length,
            separatorBuilder: (context, index) => divider,
            itemBuilder: (context, index) {
              final location = secnja[index];
              return _swipeable(
                location,
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.deepOrange.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.carpenter,
                      color: Colors.deepOrange,
                      size: 20,
                    ),
                  ),
                  title: Text(location.name),
                  subtitle: Text(
                    '${location.latitude.toStringAsFixed(5)}, ${location.longitude.toStringAsFixed(5)}',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      color: Colors.grey[400],
                    ),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.navigation, color: Colors.blue),
                    tooltip: context.l10n.parcelNavigate,
                    onPressed: () =>
                        (widget.onStartNavigation ?? onNavigateToPoint)(
                          LatLng(location.latitude, location.longitude),
                          location.name,
                        ),
                  ),
                  onTap: () => onNavigateToPoint(
                    LatLng(location.latitude, location.longitude),
                    location.name,
                  ),
                ),
              );
            },
          ),
          divider,
          _shareFooter(context, secnja),
        ],
      ),
    );
  }

  /// No marks yet: says what sečnja is for and starts marking.
  Widget _emptyCard(BuildContext context, VoidCallback onMark) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.carpenter, color: Colors.deepOrange),
                const SizedBox(width: 8),
                Text(
                  context.l10n.parcelSecnjaTitle(0),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.secnjaEmptyHint,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onMark,
              style: FilledButton.styleFrom(backgroundColor: Colors.deepOrange),
              icon: const Icon(Icons.add_location_alt),
              label: Text(context.l10n.secnjaStartMarking),
            ),
          ],
        ),
      ),
    );
  }

  Widget _shareFooter(BuildContext context, List<MapLocation> secnja) {
    final l10n = context.l10n;
    final shared = shareState != SecnjaShareState.notShared;
    final label = switch (shareState) {
      SecnjaShareState.notShared => l10n.secnjaShareAction,
      SecnjaShareState.sharedUnchanged => l10n.secnjaShareAgain,
      SecnjaShareState.sharedChanged => l10n.secnjaShareUpdate,
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.importWithdrawn)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                l10n.secnjaImportWithdrawnNote,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          if (secnja.isNotEmpty)
            FilledButton.icon(
              onPressed: widget.busy ? null : widget.onShare,
              style: FilledButton.styleFrom(backgroundColor: Colors.deepOrange),
              icon: const Icon(Icons.ios_share),
              label: Text(label),
            ),
          if (widget.onMoveToCut != null && secnja.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: OutlinedButton.icon(
                onPressed: widget.busy ? null : widget.onMoveToCut,
                icon: const Icon(Icons.done_all),
                label: Text(l10n.secnjaMoveToCutCount(secnja.length)),
              ),
            ),
          if (widget.onMark != null && secnja.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: OutlinedButton.icon(
                onPressed: widget.busy ? null : widget.onMark,
                icon: const Icon(Icons.add_location_alt),
                label: Text(l10n.secnjaMarkMore),
              ),
            ),
          if (shared)
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.expiresAt == null
                        ? ''
                        : l10n.secnjaSharedUntil(
                            Fmt.date(widget.expiresAt!.toLocal()),
                          ),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                TextButton(
                  onPressed: widget.busy ? null : widget.onRevoke,
                  child: Text(l10n.secnjaRevoke),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
