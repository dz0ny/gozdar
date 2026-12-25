import 'package:material_ui/material_ui.dart';
import 'package:latlong2/latlong.dart';

import '../l10n/l10n.dart';
import '../models/parcel.dart';
import '../services/owner_lookup_service.dart';
import '../services/public_parcel_settings.dart';
import '../services/si_valuation_service.dart';
import '../utils/text_fit.dart';
import 'owner_list.dart';
import 'auction_sheet.dart';
import 'parcel_info_widgets.dart';
import 'sheet_parts.dart';

/// Top-level groups in the long-press menu. Tapping a group drills into its
/// sub-icons (replacing the row, with a back arrow to return).
enum _MenuSection { measure }

/// Modal bottom sheet shown on map long press with location-based actions.
///
/// Rendered as a sheet (instead of a popup floating over the map tiles) so the
/// options stay readable regardless of the underlying imagery.
///
/// The sheet is a small drill-down menu: the top level shows direct actions
/// (Sečnja, Navigiraj, Uvozi/Parcela) and the Merjenje group;
/// tapping the group replaces the row with its sub-icons.
class MapLongPressMenu extends StatefulWidget {
  final VoidCallback onAddSecnja;

  /// Import / show info for the parcel under the press (labelled "Uvozi").
  final VoidCallback onImportParcel;
  final VoidCallback? onViewParcel;

  final Parcel? existingParcel;

  /// Concise info about the parcel under the press, shown as a compact header.
  /// [parcelTitle] is the main line (e.g. "Parc. 123/4"),
  /// [parcelSubtitle] a smaller line (e.g. the area "1.234 m²"), [parcelOwner]
  /// the owner(s) and [parcelAddress] their address, each on its own line. All
  /// null when no parcel sits under the long-press point (or the value is
  /// unknown).
  final String? parcelTitle;
  final String? parcelSubtitle;

  /// "BABNA POLICA (1650)", always on a line of its own.
  final String? parcelKo;

  /// Owners already known (offline database), so the owner line can list
  /// them all like a lookup's answer does.
  final OwnerInfo? parcelOwnerInfo;
  final String? parcelOwner;
  final String? parcelAddress;

  /// Owners still being looked up (Croatian parcels, from the DGU cadastre),
  /// shown in place of [parcelOwner] once they arrive.
  final Future<OwnerInfo?>? parcelOwnerLookup;

  /// GURS value of a Slovenian parcel, still being looked up.
  final Future<ParcelValuation?>? parcelValuationLookup;

  /// KO and parcel number, for its court auctions (Slovenia only).
  final (int, String)? parcelRef;

  /// Public-owner category when the parcel is publicly owned/managed (javna
  /// parcela), shown as a coloured badge. Null for private parcels.
  final PublicOwnerCategory? parcelPublicCategory;

  /// Sečnja marks on the saved parcel. Shown when above zero; tapping the
  /// line opens the parcel, where the owner can share them.
  final int parcelSecnjaCount;

  /// Navigate (compass) straight to the long-pressed point.
  final VoidCallback onNavigate;

  /// Details of the public road under the press; null hides the tile.
  final VoidCallback? onRoad;

  /// Start a distance / area measurement from the long-press menu.
  final VoidCallback onMeasureDistance;
  final VoidCallback onMeasureArea;

  /// Whether a specific offline parcel sits under the long-press point — gates
  /// the (per-parcel) mejniki toggle.
  final bool mejnikiAvailable;
  final bool showMejniki;
  final ValueChanged<bool> onToggleMejniki;

  /// Closes the (non-modal) sheet. Called by actions before they run.
  final VoidCallback onClose;

  const MapLongPressMenu({
    super.key,
    required this.onAddSecnja,
    required this.onImportParcel,
    this.onViewParcel,
    this.existingParcel,
    this.parcelTitle,
    this.parcelSubtitle,
    this.parcelKo,
    this.parcelOwnerInfo,
    this.parcelOwner,
    this.parcelAddress,
    this.parcelOwnerLookup,
    this.parcelValuationLookup,
    this.parcelRef,
    this.parcelPublicCategory,
    this.parcelSecnjaCount = 0,
    required this.onNavigate,
    this.onRoad,
    required this.onMeasureDistance,
    required this.onMeasureArea,
    required this.mejnikiAvailable,
    required this.showMejniki,
    required this.onToggleMejniki,
    required this.onClose,
  });

  /// Currently open sheet, so a new long-press replaces it instead of stacking.
  static PersistentBottomSheetController? _open;

  /// Close the open long-press sheet, if any (e.g. when switching tabs).
  static void closeOpen() {
    _open?.close();
    _open = null;
  }

  /// Present the action menu as a *non-modal* bottom sheet: no scrim and the map
  /// behind stays pannable. Returns a future that completes when it closes.
  static Future<void> show(
    BuildContext context, {
    required LatLng mapPosition,
    Parcel? existingParcel,
    required VoidCallback onAddSecnja,
    required VoidCallback onImportParcel,
    VoidCallback? onViewParcel,
    String? parcelTitle,
    String? parcelSubtitle,
    String? parcelKo,
    OwnerInfo? parcelOwnerInfo,
    String? parcelOwner,
    String? parcelAddress,
    Future<OwnerInfo?>? parcelOwnerLookup,
    Future<ParcelValuation?>? parcelValuationLookup,
    (int, String)? parcelRef,
    PublicOwnerCategory? parcelPublicCategory,
    int parcelSecnjaCount = 0,
    required VoidCallback onNavigate,
    VoidCallback? onRoad,
    required VoidCallback onMeasureDistance,
    required VoidCallback onMeasureArea,
    required bool mejnikiAvailable,
    required bool showMejniki,
    required ValueChanged<bool> onToggleMejniki,
  }) async {
    _open?.close();
    late final PersistentBottomSheetController controller;
    controller = Scaffold.of(context).showBottomSheet(
      // A slim handle of our own (see build); the stock one reserves a tall
      // empty strip above the content.
      showDragHandle: false,
      // Strip the inherited bottom safe-area inset: the sheet sits above the
      // app's nav bar (which already clears the home indicator), so reserving it
      // again just leaves dead space under the actions.
      (ctx) => MediaQuery.removePadding(
        context: ctx,
        removeBottom: true,
        child: MapLongPressMenu(
          existingParcel: existingParcel,
          onAddSecnja: onAddSecnja,
          onImportParcel: onImportParcel,
          onViewParcel: onViewParcel,
          parcelTitle: parcelTitle,
          parcelSubtitle: parcelSubtitle,
          parcelKo: parcelKo,
          parcelOwnerInfo: parcelOwnerInfo,
          parcelOwner: parcelOwner,
          parcelAddress: parcelAddress,
          parcelOwnerLookup: parcelOwnerLookup,
          parcelValuationLookup: parcelValuationLookup,
          parcelRef: parcelRef,
          parcelPublicCategory: parcelPublicCategory,
          parcelSecnjaCount: parcelSecnjaCount,
          onNavigate: onNavigate,
          onRoad: onRoad,
          onMeasureDistance: onMeasureDistance,
          onMeasureArea: onMeasureArea,
          mejnikiAvailable: mejnikiAvailable,
          showMejniki: showMejniki,
          onToggleMejniki: onToggleMejniki,
          onClose: () => controller.close(),
        ),
      ),
    );
    _open = controller;
    await controller.closed;
    if (identical(_open, controller)) _open = null;
  }

  @override
  State<MapLongPressMenu> createState() => _MapLongPressMenuState();
}

class _MapLongPressMenuState extends State<MapLongPressMenu> {
  /// Open drill-down group, or null at the top level.
  _MenuSection? _section;

  /// Owners from [MapLongPressMenu.parcelOwnerLookup] once it answers.
  OwnerInfo? _lookedUp;
  bool _lookingUp = false;

  /// Value from [MapLongPressMenu.parcelValuationLookup] once it answers.
  ParcelValuation? _valuation;
  bool _valuing = false;

  @override
  void initState() {
    super.initState();
    _lookedUp = widget.parcelOwnerInfo;
    final lookup = widget.parcelOwnerLookup;
    if (lookup != null) {
      _lookingUp = true;
      lookup.then((info) {
        if (mounted) {
          setState(() {
            _lookingUp = false;
            _lookedUp = info;
          });
        }
      });
    }
    final valuation = widget.parcelValuationLookup;
    if (valuation != null) {
      _valuing = true;
      valuation.then((v) {
        if (mounted) {
          setState(() {
            _valuing = false;
            _valuation = v;
          });
        }
      });
    }
  }

  SheetTile _tile({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) => SheetTile(icon: icon, label: label, color: color, onTap: onTap);

  /// Leaf action: closes the sheet, then runs [onTap].
  SheetTile _action({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return _tile(
      icon: icon,
      label: label,
      color: color,
      onTap: () {
        widget.onClose();
        onTap();
      },
    );
  }

  /// Group entry: drills into [section] (the sheet stays open).
  SheetTile _group({
    required IconData icon,
    required String label,
    required Color color,
    required _MenuSection section,
  }) {
    return _tile(
      icon: icon,
      label: label,
      color: color,
      onTap: () => setState(() => _section = section),
    );
  }

  /// Main action of a row: tinted with the theme's primary colour.
  Color get _primary => Theme.of(context).colorScheme.primary;

  /// Every other action: neutral, so colour never competes with the main one
  /// (and nothing reads as destructive).
  Color get _neutral => Theme.of(context).colorScheme.onSurfaceVariant;

  List<SheetTile> _topLevel() {
    return [
      // Its own tile: marking trees with the forester is a trip of its own.
      _action(
        icon: Icons.carpenter,
        label: context.l10n.mapwMenuFelling,
        color: Colors.deepOrange,
        onTap: widget.onAddSecnja,
      ),
      _group(
        icon: Icons.straighten,
        label: context.l10n.mapwMenuMeasure,
        color: _neutral,
        section: _MenuSection.measure,
      ),
      _action(
        icon: Icons.navigation,
        label: context.l10n.mapwMenuNavigate,
        color: _neutral,
        onTap: widget.onNavigate,
      ),
      if (widget.onRoad != null)
        _action(
          icon: Icons.add_road,
          label: context.l10n.mapwMenuRoad,
          color: _neutral,
          onTap: widget.onRoad!,
        ),
      if (widget.existingParcel != null)
        _action(
          icon: Icons.visibility,
          label: context.l10n.mapwMenuParcel,
          color: _neutral,
          onTap: () => widget.onViewParcel?.call(),
        )
      else
        _action(
          icon: Icons.download,
          label: context.l10n.mapwMenuImport,
          color: _neutral,
          onTap: widget.onImportParcel,
        ),
    ];
  }

  /// Lines a header text may take: all it needs once the text is enlarged,
  /// since the sheet scrolls then.
  int? _lines(int normal) => needsRoomyLayout(context) ? null : normal;

  /// An ellipsis without a line limit would still cut the text to one line.
  TextOverflow? get _overflow =>
      needsRoomyLayout(context) ? null : TextOverflow.ellipsis;

  /// One header line: an accent icon and the text.
  Widget _headerLine(IconData icon, String text, {bool bold = false}) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(icon, size: 22, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              maxLines: _lines(1),
              overflow: _overflow,
              style: bold
                  ? theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    )
                  : theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w400,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _parcelTitleLine() =>
      _headerLine(Icons.terrain, widget.parcelTitle!, bold: true);

  /// The parcel under the press, one line per fact below its title: KO, area,
  /// owners, address, value and the public-parcel badge.
  Widget _parcelDetails() {
    final cs = Theme.of(context).colorScheme;
    final looked = _lookedUp;
    final owner = looked != null
        ? ownerSummary(looked.owners)
        : widget.parcelOwner;
    final address = widget.parcelAddress ?? looked?.address;
    final hasOwner = owner != null && owner.isNotEmpty;
    final hasAddress = address != null && address.isNotEmpty;
    // Other owners or the source to check them in: a tap shows them.
    final manyOwners = looked != null && looked.hasDetails;
    final cat = widget.parcelPublicCategory;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.parcelKo != null)
            _headerLine(Icons.location_city, widget.parcelKo!),
          if (widget.parcelSubtitle != null &&
              widget.parcelSubtitle!.isNotEmpty)
            _headerLine(Icons.straighten, widget.parcelSubtitle!),
          if (widget.parcelSecnjaCount > 0)
            InkWell(
              // Closes the sheet first, or it stays over the parcel screen.
              onTap: widget.onViewParcel == null
                  ? null
                  : () {
                      widget.onClose();
                      widget.onViewParcel!();
                    },
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    const Icon(
                      Icons.carpenter,
                      size: 22,
                      color: Colors.deepOrange,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '🪓 ${context.l10n.secnjaForCutCount(widget.parcelSecnjaCount)}',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: Colors.deepOrange,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                    if (widget.onViewParcel != null)
                      const Icon(
                        Icons.chevron_right,
                        size: 22,
                        color: Colors.deepOrange,
                      ),
                  ],
                ),
              ),
            ),
          if (hasOwner)
            InkWell(
              onTap: manyOwners
                  ? () => OwnersSheet.show(
                      context,
                      owners: looked.owners,
                      info: looked,
                    )
                  : null,
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.person, size: 22, color: cs.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            owner,
                            maxLines: _lines(2),
                            overflow: _overflow,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w400),
                          ),
                          if (looked != null) OwnerSourceCaption(info: looked),
                        ],
                      ),
                    ),
                    if (manyOwners)
                      Icon(Icons.chevron_right, size: 22, color: cs.primary),
                  ],
                ),
              ),
            )
          else if (_lookingUp)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  Icon(Icons.person, size: 22, color: cs.onSurfaceVariant),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      context.l10n.parcelFoundOwnersLoading,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),
          if (hasAddress)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.home_outlined, size: 22, color: cs.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      address,
                      maxLines: _lines(2),
                      overflow: _overflow,
                      style: Theme.of(context).textTheme.bodyLarge
                          ?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),
          if (_valuation != null && !_valuation!.isUnvalued)
            InkWell(
              onTap: () => ParcelValuationCard.show(context, _valuation!),
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    Icon(Icons.euro, size: 22, color: cs.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        valuationSummary(context, _valuation!),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w400),
                      ),
                    ),
                    Icon(Icons.chevron_right, size: 22, color: cs.primary),
                  ],
                ),
              ),
            )
          else if (_valuing)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  Icon(Icons.euro, size: 22, color: cs.onSurfaceVariant),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      context.l10n.valuationLoading,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),
          if (widget.parcelRef case (final sifko, final parcela))
            ParcelAuctionLine(sifko: sifko, parcela: parcela),
          if (cat != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: cat.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      context.l10n.mapwPublicParcel(cat.label),
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: cat.color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// First tile of a group's row: back to the top level.
  SheetTile _backTile() {
    return _tile(
      icon: Icons.arrow_back,
      label: context.l10n.commonBack,
      color: _neutral,
      onTap: () => setState(() => _section = null),
    );
  }

  List<SheetTile> _measureSection() {
    return [
      _backTile(),
      _action(
        icon: Icons.route,
        label: context.l10n.mapwMenuDistance,
        color: _primary,
        onTap: widget.onMeasureDistance,
      ),
      _action(
        icon: Icons.square_foot,
        label: context.l10n.mapwArea,
        color: _neutral,
        onTap: widget.onMeasureArea,
      ),
      if (widget.mejnikiAvailable)
        _action(
          icon: Icons.scatter_plot,
          label: context.l10n.mapwMenuBoundaries,
          // Tinted while the boundary points are shown (on/off state).
          color: widget.showMejniki ? _primary : _neutral,
          onTap: () => widget.onToggleMejniki(!widget.showMejniki),
        ),
    ];
  }

  List<SheetTile> _sectionTiles(_MenuSection section) {
    switch (section) {
      case _MenuSection.measure:
        return _measureSection();
    }
  }

  @override
  Widget build(BuildContext context) {
    final section = _section;
    final tiles = section == null ? _topLevel() : _sectionTiles(section);
    final hasParcel = widget.parcelTitle != null;
    // No bottom safe-area inset: the sheet sits above the nav bar, which already
    // accounts for the home indicator — adding it here leaves dead space.
    return SafeArea(
      top: false,
      bottom: false,
      child: ConstrainedBox(
        // Keep some map in view; a longer menu scrolls.
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Outside the scroll view, so the sheet can be dragged away.
              const SheetHandle(),
              Flexible(
                child: SingleChildScrollView(
                  // A group starts at its back tile, not where the top level
                  // was scrolled to.
                  key: ValueKey(section),
                  padding: const EdgeInsets.only(bottom: 12),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final row = SheetTileRow.fits(
                        context,
                        tiles,
                        constraints.maxWidth,
                      );
                      // The parcel stays in view in the groups too, so the
                      // sheet keeps its height; a group's row starts with a
                      // back tile.
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (hasParcel)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(4, 2, 4, 0),
                              child: _parcelTitleLine(),
                            ),
                          if (row) ...[
                            if (hasParcel) _parcelDetails(),
                            SheetTileRow(tiles),
                          ] else ...[
                            // Enlarged text makes the details long, so the
                            // actions come first.
                            const SizedBox(height: 4),
                            SheetTileList(tiles),
                            if (hasParcel) _parcelDetails(),
                          ],
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
