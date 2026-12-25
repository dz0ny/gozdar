import 'package:material_ui/material_ui.dart';

import 'map_dialogs.dart';

import 'package:latlong2/latlong.dart';

import '../l10n/l10n.dart';
import '../utils/parcel_labels.dart';
import '../models/map_location.dart';
import '../models/log_entry.dart';
import '../models/parcel.dart';
import '../models/navigation_target.dart';
import '../utils/formats.dart';
import '../utils/text_fit.dart';

/// Bottom sheet displaying saved locations and logs with navigation and edit options
class SavedLocationsSheet extends StatelessWidget {
  final List<MapLocation> locations;
  final List<LogEntry> logs;
  final List<Parcel> parcels;
  final void Function(NavigationTarget target) onNavigate;
  final void Function(MapLocation location) onEdit;
  final void Function(MapLocation location) onDelete;
  final void Function()? onAddByCoordinates;

  /// Deletes a location after a swipe to the left. Returns true when it is
  /// gone. Null turns swiping off.
  final Future<bool> Function(MapLocation location)? onSwipeDelete;

  /// Opens a parcel from its group header. Null makes headers plain text.
  final void Function(Parcel parcel)? onOpenParcel;

  /// Sends a parcel's marked trees to the logger from its group header.
  final void Function(Parcel parcel)? onShareSecnja;

  const SavedLocationsSheet({
    super.key,
    required this.locations,
    this.logs = const [],
    this.parcels = const [],
    required this.onNavigate,
    required this.onEdit,
    required this.onDelete,
    this.onAddByCoordinates,
    this.onSwipeDelete,
    this.onOpenParcel,
    this.onShareSecnja,
  });

  /// Show the saved locations sheet as a modal bottom sheet
  static Future<void> show({
    required BuildContext context,
    required List<MapLocation> locations,
    List<LogEntry> logs = const [],
    List<Parcel> parcels = const [],
    required void Function(NavigationTarget target) onNavigate,
    required void Function(MapLocation location) onEdit,
    required void Function(MapLocation location) onDelete,
    void Function()? onAddByCoordinates,
    Future<bool> Function(MapLocation location)? onSwipeDelete,
    void Function(Parcel parcel)? onOpenParcel,
    void Function(Parcel parcel)? onShareSecnja,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Material(
            // ListTiles paint their background and ink on the nearest
            // Material; this one sits above the sheet's colour.
            type: MaterialType.transparency,
            child: _SwipeableContent(
              scrollController: scrollController,
              locations: locations,
              logs: logs,
              parcels: parcels,
              onNavigate: onNavigate,
              onEdit: onEdit,
              onDelete: onDelete,
              onAddByCoordinates: onAddByCoordinates,
              onSwipeDelete: onSwipeDelete,
              onOpenParcel: onOpenParcel,
              onShareSecnja: onShareSecnja,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _SwipeableContent(
      scrollController: ScrollController(),
      locations: locations,
      logs: logs,
      parcels: parcels,
      onNavigate: onNavigate,
      onEdit: onEdit,
      onDelete: onDelete,
      onAddByCoordinates: onAddByCoordinates,
      onSwipeDelete: onSwipeDelete,
      onOpenParcel: onOpenParcel,
      onShareSecnja: onShareSecnja,
    );
  }
}

/// Keeps the sheet's list in step with swipe deletes: a swiped row must leave
/// the list at once, or Dismissible fails.
class _SwipeableContent extends StatefulWidget {
  final ScrollController scrollController;
  final List<MapLocation> locations;
  final List<LogEntry> logs;
  final List<Parcel> parcels;
  final void Function(NavigationTarget target) onNavigate;
  final void Function(MapLocation location) onEdit;
  final void Function(MapLocation location) onDelete;
  final void Function()? onAddByCoordinates;
  final Future<bool> Function(MapLocation location)? onSwipeDelete;

  /// Opens a parcel from its group header. Null makes headers plain text.
  final void Function(Parcel parcel)? onOpenParcel;

  /// Sends a parcel's marked trees to the logger from its group header.
  final void Function(Parcel parcel)? onShareSecnja;

  const _SwipeableContent({
    required this.scrollController,
    required this.locations,
    required this.logs,
    required this.parcels,
    required this.onNavigate,
    required this.onEdit,
    required this.onDelete,
    this.onAddByCoordinates,
    this.onSwipeDelete,
    this.onOpenParcel,
    this.onShareSecnja,
  });

  @override
  State<_SwipeableContent> createState() => _SwipeableContentState();
}

class _SwipeableContentState extends State<_SwipeableContent> {
  final _removed = <int>{};

  /// Open groups by [_groupKey]. Groups start closed so the sheet reads as a
  /// list of parcels; a tap on a header reveals its points.
  final _open = <int>{};

  @override
  Widget build(BuildContext context) {
    final swipe = widget.onSwipeDelete;
    return _ContentWidget(
      scrollController: widget.scrollController,
      locations: widget.locations
          .where((l) => !_removed.contains(l.id))
          .toList(),
      logs: widget.logs,
      parcels: widget.parcels,
      onNavigate: widget.onNavigate,
      onEdit: widget.onEdit,
      onDelete: widget.onDelete,
      onAddByCoordinates: widget.onAddByCoordinates,
      onSwipeDelete: swipe == null
          ? null
          : (location) async {
              final confirmed = await MapDialogs.showDeleteLocationDialog(
                context: context,
                location: location,
              );
              if (!confirmed) return false;
              return swipe(location);
            },
      onSwiped: (location) => setState(() => _removed.add(location.id)),
      onOpenParcel: widget.onOpenParcel,
      onShareSecnja: widget.onShareSecnja,
      open: _open,
      onToggle: (key) => setState(() {
        if (!_open.remove(key)) _open.add(key);
      }),
    );
  }
}

/// Key of a group in the open set: the parcel id, or -1 outside every parcel.
int _groupKey(Parcel? parcel) => parcel?.id ?? -1;

/// Saved items on one parcel, or outside every parcel when [parcel] is null.
class _ParcelGroup {
  final Parcel? parcel;
  final locations = <MapLocation>[];
  final logs = <LogEntry>[];

  _ParcelGroup(this.parcel);
}

class _ContentWidget extends StatelessWidget {
  final ScrollController scrollController;
  final List<MapLocation> locations;
  final List<LogEntry> logs;
  final List<Parcel> parcels;
  final void Function(NavigationTarget target) onNavigate;
  final void Function(MapLocation location) onEdit;
  final void Function(MapLocation location) onDelete;
  final void Function()? onAddByCoordinates;

  /// Deletes a location after a swipe to the left. Returns true when it is
  /// gone. Null turns swiping off.
  final Future<bool> Function(MapLocation location)? onSwipeDelete;

  /// Opens a parcel from its group header. Null makes headers plain text.
  final void Function(Parcel parcel)? onOpenParcel;

  /// Sends a parcel's marked trees to the logger from its group header.
  final void Function(Parcel parcel)? onShareSecnja;
  final void Function(MapLocation location)? onSwiped;

  /// Keys of the open groups.
  final Set<int> open;
  final void Function(int key) onToggle;

  const _ContentWidget({
    required this.scrollController,
    required this.locations,
    required this.logs,
    required this.parcels,
    required this.onNavigate,
    required this.onEdit,
    required this.onDelete,
    this.onAddByCoordinates,
    this.onSwipeDelete,
    this.onOpenParcel,
    this.onShareSecnja,
    this.onSwiped,
    this.open = const {},
    required this.onToggle,
  });

  /// Wraps a location row so a swipe to the left deletes it.
  Widget _swipeable(MapLocation location, Widget child) {
    final delete = onSwipeDelete;
    if (delete == null) return child;
    return Dismissible(
      key: ValueKey('location_${location.id}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => delete(location),
      onDismissed: (_) => onSwiped?.call(location),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Colors.red,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: child,
    );
  }

  /// Parcel of a sečnja mark by its link, of anything else by its position.
  /// The smallest parcel wins when parcels overlap.
  Parcel? _parcelFor(int? parcelId, double lat, double lng) {
    if (parcelId != null) {
      for (final p in parcels) {
        if (p.id == parcelId) return p;
      }
    }
    Parcel? best;
    for (final p in parcels) {
      if (!p.containsPoint(LatLng(lat, lng))) continue;
      if (best == null || p.areaM2 < best.areaM2) best = p;
    }
    return best;
  }

  /// Groups locations and logs by parcel: parcels by name, then the items
  /// outside every parcel. Inside a group: points, sečnja, then logs.
  List<_ParcelGroup> _groups(List<LogEntry> geolocatedLogs) {
    final byParcel = <Parcel?, _ParcelGroup>{};
    _ParcelGroup groupOf(Parcel? p) =>
        byParcel.putIfAbsent(p, () => _ParcelGroup(p));
    final sorted = [
      ...locations.where((l) => !l.isSecnja),
      ...locations.where((l) => l.isSecnja),
    ];
    for (final l in sorted) {
      groupOf(_parcelFor(l.parcelId, l.latitude, l.longitude)).locations.add(l);
    }
    for (final log in geolocatedLogs) {
      groupOf(_parcelFor(log.parcelId, log.latitude!, log.longitude!)).logs
          .add(log);
    }
    final named = byParcel.values.where((g) => g.parcel != null).toList()
      ..sort(
        (a, b) => a.parcel!.name.toLowerCase().compareTo(
          b.parcel!.name.toLowerCase(),
        ),
      );
    return [...named, ?byParcel[null]];
  }

  @override
  Widget build(BuildContext context) {
    // Filter logs with location
    final geolocatedLogs = logs.where((log) => log.hasLocation).toList();
    final totalCount = locations.length + geolocatedLogs.length;
    final groups = _groups(geolocatedLogs);
    bool isOpen(_ParcelGroup g) => open.contains(_groupKey(g.parcel));

    return Column(
      children: [
        // Handle bar
        Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        // Header
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 8, 4),
          child: Row(
            children: [
              Icon(Icons.place, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.l10n.mapwSavedLocations,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$totalCount',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              if (onAddByCoordinates != null) ...[
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.add_location_alt),
                  tooltip: context.l10n.mapwAddByCoordinates,
                  onPressed: () {
                    Navigator.pop(context);
                    onAddByCoordinates!();
                  },
                ),
              ],
            ],
          ),
        ),
        // List
        Expanded(
          child: totalCount == 0
              ? _buildEmptyState(context)
              : ListView(
                  controller: scrollController,
                  children: [
                    for (final group in groups) ...[
                      if (group.parcel case final parcel?)
                        _ParcelHeader(
                          parcel: parcel,
                          count: group.locations.length + group.logs.length,
                          secnjaCount: group.locations
                              .where((l) => l.isSecnja)
                              .length,
                          expanded: isOpen(group),
                          onToggle: () => onToggle(_groupKey(parcel)),
                          onShare:
                              onShareSecnja == null ||
                                  !group.locations.any((l) => l.isSecnja)
                              ? null
                              : () {
                                  Navigator.pop(context);
                                  onShareSecnja!(parcel);
                                },
                          onOpen: onOpenParcel == null
                              ? null
                              : () {
                                  Navigator.pop(context);
                                  onOpenParcel!(parcel);
                                },
                        )
                      else
                        _SectionHeader(
                          icon: Icons.not_listed_location,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          title: context.l10n.secnjaOutsideParcel,
                          count: group.locations.length + group.logs.length,
                          expanded: isOpen(group),
                          onToggle: () => onToggle(_groupKey(null)),
                        ),
                      if (isOpen(group)) ...[
                        for (final location in group.locations)
                          _swipeable(
                            location,
                            _LocationListTile(
                              location: location,
                              onNavigate: onNavigate,
                              onEdit: onEdit,
                              onDelete: onDelete,
                            ),
                          ),
                        for (final log in group.logs)
                          _LogListTile(log: log, onNavigate: onNavigate),
                      ],
                    ],
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.location_off,
            size: 48,
            color: colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.mapwNoSavedLocations,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// Rows of an open group sit indented under its card.
const _itemPadding = EdgeInsets.only(left: 32, right: 8);

/// Rounded tile behind a group header, so closed groups read as a list.
class _GroupCard extends StatelessWidget {
  final VoidCallback? onTap;
  final Widget child;

  const _GroupCard({this.onTap, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
      child: Material(
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: child),
      ),
    );
  }
}

/// Chevron that turns down when its group is open.
class _ExpandIcon extends StatelessWidget {
  final bool expanded;

  const _ExpandIcon({required this.expanded});

  @override
  Widget build(BuildContext context) {
    return AnimatedRotation(
      turns: expanded ? 0.25 : 0,
      duration: const Duration(milliseconds: 150),
      child: Icon(
        Icons.chevron_right,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// Group header of one parcel: its number or name, the k.o. and the owner,
/// as in Moj gozd. Tapping it opens or closes the group; the eye opens the
/// parcel.
class _ParcelHeader extends StatelessWidget {
  final Parcel parcel;
  final int count;

  /// Trees marked for felling in this group, shown as a badge.
  final int secnjaCount;
  final bool expanded;

  final VoidCallback? onToggle;
  final VoidCallback? onOpen;

  /// Deli sekaču for the trees marked here. Null hides it.
  final VoidCallback? onShare;

  const _ParcelHeader({
    required this.parcel,
    required this.count,
    this.secnjaCount = 0,
    required this.expanded,
    this.onToggle,
    this.onOpen,
    this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sifko = parcel.cadastralMunicipality;
    final owner = parcel.owner?.trim();
    final details = [
      if (sifko != null) koLabel(sifko),
      if (owner != null && owner.isNotEmpty) owner,
    ].join(' · ');
    final roomy = needsRoomyLayout(context);
    return _GroupCard(
      onTap: onToggle,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 6, 0, 6),
        child: Row(
          children: [
            if (onToggle != null) ...[
              _ExpandIcon(expanded: expanded),
              const SizedBox(width: 4),
            ],
            Icon(Icons.forest, size: 20, color: theme.colorScheme.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          parcelTitle(parcel),
                          maxLines: roomy ? null : 1,
                          overflow: roomy ? null : TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      // Only trees here: the saw badge already counts them.
                      if (count != secnjaCount) ...[
                        const SizedBox(width: 4),
                        Text(
                          '($count)',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      if (secnjaCount > 0) ...[
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.carpenter,
                          size: 14,
                          color: Colors.deepOrange,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '$secnjaCount',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.deepOrange,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (details.isNotEmpty)
                    Text(
                      details,
                      maxLines: roomy ? null : 1,
                      overflow: roomy ? null : TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            if (onShare != null)
              IconButton(
                icon: const Icon(Icons.ios_share),
                tooltip: context.l10n.secnjaShareAction,
                color: Colors.deepOrange,
                onPressed: onShare,
              ),
            if (onOpen != null)
              IconButton(
                icon: const Icon(Icons.visibility),
                tooltip: context.l10n.mapwMenuParcel,
                color: theme.colorScheme.onSurfaceVariant,
                onPressed: onOpen,
              ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final int count;
  final bool expanded;

  final VoidCallback? onToggle;

  const _SectionHeader({
    required this.icon,
    required this.color,
    required this.title,
    required this.count,
    required this.expanded,
    this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return _GroupCard(
      onTap: onToggle,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 14, 12, 14),
        child: Row(
          children: [
            if (onToggle != null) ...[
              _ExpandIcon(expanded: expanded),
              const SizedBox(width: 4),
            ],
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(color: color, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '($count)',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LocationListTile extends StatelessWidget {
  final MapLocation location;
  final void Function(NavigationTarget target) onNavigate;
  final void Function(MapLocation location) onEdit;
  final void Function(MapLocation location) onDelete;

  const _LocationListTile({
    required this.location,
    required this.onNavigate,
    required this.onEdit,
    required this.onDelete,
  });

  /// Get icon and color based on location type
  (IconData, Color) _getIconAndColor() {
    if (location.isSecnja) {
      return (Icons.carpenter, Colors.deepOrange);
    }
    return (Icons.location_on, Colors.orange);
  }

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _getIconAndColor();
    return ListTile(
      dense: true,
      visualDensity: VisualDensity.compact,
      contentPadding: _itemPadding,
      leading: CircleAvatar(
        radius: 16,
        backgroundColor: color.withValues(alpha: 0.2),
        child: Icon(icon, color: color, size: 18),
      ),
      title: Text(location.name),
      trailing: PopupMenuButton<String>(
        onSelected: (value) {
          Navigator.pop(context); // Close sheet first
          if (value == 'navigate') {
            onNavigate(
              NavigationTarget(
                location: LatLng(location.latitude, location.longitude),
                name: location.name,
              ),
            );
          } else if (value == 'edit') {
            onEdit(location);
          } else if (value == 'delete') {
            onDelete(location);
          }
        },
        itemBuilder: (context) => [
          PopupMenuItem(
            value: 'navigate',
            child: ListTile(
              leading: const Icon(Icons.navigation),
              title: Text(context.l10n.mapwMenuNavigate),
              contentPadding: EdgeInsets.zero,
            ),
          ),
          PopupMenuItem(
            value: 'edit',
            child: ListTile(
              leading: const Icon(Icons.edit),
              title: Text(context.l10n.mapwRename),
              contentPadding: EdgeInsets.zero,
            ),
          ),
          PopupMenuItem(
            value: 'delete',
            child: ListTile(
              leading: Icon(
                Icons.delete,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(
                context.l10n.commonDelete,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
      onTap: () {
        Navigator.pop(context);
        onNavigate(
          NavigationTarget(
            location: LatLng(location.latitude, location.longitude),
            name: location.name,
          ),
        );
      },
    );
  }
}

class _LogListTile extends StatelessWidget {
  final LogEntry log;
  final void Function(NavigationTarget target) onNavigate;

  const _LogListTile({required this.log, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      visualDensity: VisualDensity.compact,
      contentPadding: _itemPadding,
      leading: CircleAvatar(
        radius: 16,
        backgroundColor: const Color(0xFFD4A574).withValues(alpha: 0.18),
        child: const Icon(Icons.forest, color: Color(0xFFD4A574), size: 18),
      ),
      title: Text(Fmt.m3(log.volume)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (log.diameter != null && log.length != null)
            Text(
              'Ø ${Fmt.num(log.diameter!, 0)} cm × ${Fmt.num(log.length!, 1)} m',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
        ],
      ),
      trailing: IconButton(
        icon: const Icon(Icons.navigation),
        onPressed: () {
          Navigator.pop(context);
          onNavigate(
            NavigationTarget(
              location: LatLng(log.latitude!, log.longitude!),
              name: Fmt.m3(log.volume),
            ),
          );
        },
      ),
      onTap: () {
        Navigator.pop(context);
        onNavigate(
          NavigationTarget(
            location: LatLng(log.latitude!, log.longitude!),
            name: Fmt.m3(log.volume),
          ),
        );
      },
    );
  }
}
