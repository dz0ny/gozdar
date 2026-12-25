import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';

import 'package:latlong2/latlong.dart';

import '../models/map_layer.dart';
import '../models/map_mode.dart';
import '../services/public_parcel_settings.dart';
import '../utils/text_fit.dart';
import 'layer_descriptions.dart';
import 'layer_preview.dart';
import 'map_mode_ui.dart';

/// Modern bottom sheet for selecting map base layer and overlays
class MapLayerSelector extends StatefulWidget {
  final MapLayer currentBaseLayer;
  final Set<MapLayerType> activeOverlays;
  final String? workerUrl;

  /// Map centre: previews show it, and in Croatia the sheet offers Croatian
  /// layers instead of Slovenian ones ([croatianView]).
  final LatLng? center;
  final bool croatianView;
  final ValueChanged<MapLayer> onBaseLayerChanged;
  final ValueChanged<MapLayerType> onOverlayToggled;

  /// Current map mode. With [onModeChanged] the sheet opens on a "Namen"
  /// tab that lists the mode's layers; both callbacks return what the map
  /// shows afterwards.
  final MapMode? mode;
  final ModeLayers Function(MapMode mode)? onModeChanged;
  final ModeLayers Function()? onResetMode;
  final VoidCallback? onImportFile;
  final VoidCallback? onDownloadTiles;

  /// Whether the developer-unlocked Vlake (forest skid-road) layer is available.
  /// When true, a toggle appears under the Infrastruktura section.
  final bool vlakeAvailable;

  /// Current visibility of the Vlake overlay.
  final bool vlakeVisible;

  /// Called when the Vlake overlay is toggled from the selector.
  final ValueChanged<bool>? onVlakeToggled;

  final bool publicParcelsAvailable;
  final VoidCallback? onPublicParcelsChanged;

  /// Court auctions layer (Slovenia), under Posebno.
  final bool auctionsVisible;
  final ValueChanged<bool>? onAuctionsToggled;

  const MapLayerSelector({
    super.key,
    required this.currentBaseLayer,
    required this.activeOverlays,
    required this.workerUrl,
    this.center,
    this.croatianView = false,
    required this.onBaseLayerChanged,
    required this.onOverlayToggled,
    this.mode,
    this.onModeChanged,
    this.onResetMode,
    this.onImportFile,
    this.onDownloadTiles,
    this.vlakeAvailable = false,
    this.vlakeVisible = false,
    this.onVlakeToggled,
    this.publicParcelsAvailable = false,
    this.onPublicParcelsChanged,
    this.auctionsVisible = false,
    this.onAuctionsToggled,
  });

  /// Show the layer selector as a modal bottom sheet
  static Future<void> show({
    required BuildContext context,
    required MapLayer currentBaseLayer,
    required Set<MapLayerType> activeOverlays,
    required String? workerUrl,
    LatLng? center,
    bool croatianView = false,
    required ValueChanged<MapLayer> onBaseLayerChanged,
    required ValueChanged<MapLayerType> onOverlayToggled,
    MapMode? mode,
    ModeLayers Function(MapMode mode)? onModeChanged,
    ModeLayers Function()? onResetMode,
    VoidCallback? onImportFile,
    VoidCallback? onDownloadTiles,
    bool vlakeAvailable = false,
    bool vlakeVisible = false,
    ValueChanged<bool>? onVlakeToggled,
    bool publicParcelsAvailable = false,
    VoidCallback? onPublicParcelsChanged,
    bool auctionsVisible = false,
    ValueChanged<bool>? onAuctionsToggled,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        // Large text needs the height.
        initialChildSize: needsRoomyLayout(context) ? 0.95 : 0.75,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: MapLayerSelector(
            currentBaseLayer: currentBaseLayer,
            activeOverlays: activeOverlays,
            workerUrl: workerUrl,
            center: center,
            croatianView: croatianView,
            onBaseLayerChanged: onBaseLayerChanged,
            onOverlayToggled: onOverlayToggled,
            mode: mode,
            onModeChanged: onModeChanged,
            onResetMode: onResetMode,
            onImportFile: onImportFile,
            onDownloadTiles: onDownloadTiles,
            vlakeAvailable: vlakeAvailable,
            vlakeVisible: vlakeVisible,
            onVlakeToggled: onVlakeToggled,
            publicParcelsAvailable: publicParcelsAvailable,
            onPublicParcelsChanged: onPublicParcelsChanged,
            auctionsVisible: auctionsVisible,
            onAuctionsToggled: onAuctionsToggled,
          ),
        ),
      ),
    );
  }

  @override
  State<MapLayerSelector> createState() => _MapLayerSelectorState();
}

class _MapLayerSelectorState extends State<MapLayerSelector>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();
  final String _searchQuery = '';
  final Map<OverlayCategory, bool> _expandedCategories = {};

  // Local state for selections
  late MapLayer _selectedBaseLayer;
  late Set<MapLayerType> _selectedOverlays;
  late bool _vlakeVisible;
  late bool _auctionsVisible;
  MapMode? _mode;

  bool get _hasModes => widget.mode != null && widget.onModeChanged != null;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _hasModes ? 3 : 2, vsync: this);
    _mode = widget.mode;

    // Initialize local state from widget
    _selectedBaseLayer = widget.currentBaseLayer;
    _selectedOverlays = Set.from(widget.activeOverlays);
    _vlakeVisible = widget.vlakeVisible;
    _auctionsVisible = widget.auctionsVisible;

    // Expand categories that have active overlays
    for (final category in OverlayCategory.values) {
      final hasActiveOverlay =
          MapLayer.overlaysByCategory[category]?.any(
            (layer) => _selectedOverlays.contains(layer.type),
          ) ??
          false;
      _expandedCategories[category] = hasActiveOverlay;
    }
    // Expand Infrastruktura when the Vlake layer is available and shown, so the
    // user can see its toggle right away.
    if (widget.vlakeAvailable && _vlakeVisible) {
      _expandedCategories[OverlayCategory.infrastruktura] = true;
    }
    if (_auctionsVisible) {
      _expandedCategories[OverlayCategory.posebno] = true;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  static const _tabStyle = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final roomy = needsRoomyLayout(context);
    // The icon, its margin and one line of text.
    final tabHeight = math.max(
      56.0,
      30 + MediaQuery.textScalerOf(context).scale(13) * 1.5,
    );
    final tabs = [
      if (_hasModes) (Icons.explore_outlined, l10n.mapwTabPurpose),
      (Icons.layers, l10n.mapwTabBase),
      (Icons.tune, l10n.mapwTabOverlays),
    ];
    // Equal tabs while every label fits its share, else tabs as wide as
    // their labels in a row that scrolls sideways.
    final share = (MediaQuery.sizeOf(context).width - 40) / tabs.length - 8;
    final tabsFit = tabs.every(
      (t) => textFits(context, t.$2, style: _tabStyle, width: share),
    );
    return SafeArea(
      child: Column(
        children: [
          // Drag handle
          Center(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.onSurfaceVariant
                    .withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          // Header with tabs
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.mapwLayersTitle,
                    style:
                        (roomy
                                ? Theme.of(context).textTheme.titleLarge
                                : Theme.of(context).textTheme.headlineSmall)
                            ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          // Tabs
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
            ),
            child: TabBar(
              controller: _tabController,
              isScrollable: !tabsFit,
              tabAlignment: tabsFit ? null : TabAlignment.start,
              labelPadding: EdgeInsets.symmetric(horizontal: tabsFit ? 4 : 12),
              indicator: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).colorScheme.primary
                        .withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              labelColor: Theme.of(context).colorScheme.onPrimary,
              unselectedLabelColor: Theme.of(context)
                  .colorScheme
                  .onSurfaceVariant,
              labelStyle: _tabStyle,
              unselectedLabelStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
              dividerColor: Colors.transparent,
              indicatorSize: TabBarIndicatorSize.tab,
              splashFactory: NoSplash.splashFactory,
              overlayColor: WidgetStateProperty.all(Colors.transparent),
              tabs: [
                for (final (icon, label) in tabs)
                  Tab(
                    height: tabHeight,
                    icon: Icon(icon, size: 22),
                    iconMargin: const EdgeInsets.only(bottom: 4),
                    text: label,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Tab views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                if (_hasModes) _buildPurposeTab(),
                _buildBaseLayersTab(),
                _buildOverlaysTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Mirrors what the map shows after a mode change or reset.
  void _showModeLayers(MapMode mode, ModeLayers layers) {
    setState(() {
      _mode = mode;
      _selectedBaseLayer =
          MapMode.baseLayerOf(layers.base) ?? _selectedBaseLayer;
      _selectedOverlays = {...layers.overlays};
    });
  }

  /// Hides Croatian layers outside the Croatian UI, and layers that need a
  /// worker the app has none of.
  bool _offered(MapLayer layer) {
    if (layer.isCroatian && !_croatianUi && context.l10n.localeName != 'hr') {
      return false;
    }
    // Slovenian maps don't cover Croatia.
    if (layer.isSlovenian && _croatianUi) return false;
    return layer.isLocalVector ||
        layer.resolveUrlTemplate(widget.workerUrl) != null;
  }

  /// The map shows Croatia: offer Croatian layers, not Slovenian ones.
  bool get _croatianUi => widget.croatianView;

  /// The layers for the current purpose: mode chips, the mode's base maps
  /// and overlays. Every layer is still under the other two tabs.
  Widget _buildPurposeTab() {
    final mode = _mode!;
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final bases = mode.basesFor(croatian: _croatianUi).where(_offered).toList();
    final overlays = mode
        .overlaysFor(croatian: _croatianUi)
        .where(_offered)
        .toList();
    final modes = MapMode.valuesFor(croatian: _croatianUi);
    final showVlake = mode == MapMode.teren && widget.vlakeAvailable;
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        // As tall as the longest label needs.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 112),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, m) in modes.indexed) ...[
                  if (i > 0) const SizedBox(width: 10),
                  _buildModeChip(
                    m,
                    selected: m == mode,
                    onTap: () {
                      if (m == mode) return;
                      _showModeLayers(m, widget.onModeChanged!(m));
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          mode.description(l10n),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        _buildBaseLayerSection(l10n.mapwModeBase, bases),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            l10n.mapwModeOverlays,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
        ),
        Card(
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              ...overlays.map(_buildOverlayTile),
              if (showVlake) _buildVlakeTile(),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (widget.onResetMode != null)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => _showModeLayers(mode, widget.onResetMode!()),
              icon: const Icon(Icons.restart_alt, size: 20),
              label: Text(l10n.mapwModeReset),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 24),
          child: Text(
            l10n.mapwAllLayersHint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  /// A small picture card for [mode] in the purpose tab.
  Widget _buildModeChip(
    MapMode mode, {
    required bool selected,
    required VoidCallback onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final defaults = mode.defaultsFor(croatian: _croatianUi);
    final layers = [
      ?MapMode.baseLayerOf(defaults.base),
      for (final l in mode.overlays)
        if (defaults.overlays.contains(l.type)) l,
    ];
    final label = mode.label(context.l10n);
    final labelStyle = Theme.of(context).textTheme.labelMedium?.copyWith(
      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      color: selected ? colorScheme.primary : null,
      height: 1.1,
    );
    // Wide enough for the longest word, bold as when selected.
    final width = math.max(
      84.0,
      longestWordWidth(
        context,
        label,
        style: labelStyle?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: width,
        child: Column(
          children: [
            DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: selected ? colorScheme.primary : Colors.transparent,
                  width: 3,
                ),
              ),
              child: LayerPreview(
                layers: layers,
                workerUrl: widget.workerUrl,
                center: widget.center,
                size: 72,
                borderRadius: BorderRadius.circular(14),
                fallbackIcon: mode.icon,
              ),
            ),
            const SizedBox(height: 6),
            Text(label, textAlign: TextAlign.center, style: labelStyle),
          ],
        ),
      ),
    );
  }

  Widget _buildBaseLayersTab() {
    final slovenian = _buildBaseLayerSection(context.l10n.mapwSlovenianMaps, [
      MapLayer.ortofoto,
      MapLayer.ortofoto2023,
      MapLayer.ortofoto2022,
      MapLayer.dofIr,
      MapLayer.dtk50,
      MapLayer.ttn,
      MapLayer.dmr,
      MapLayer.lidar,
    ]);
    final international = _buildBaseLayerSection(
      context.l10n.mapwInternationalMaps,
      [
        MapLayer.openStreetMap,
        MapLayer.openTopoMap,
        MapLayer.esriWorldImagery,
        MapLayer.esriTopoMap,
      ],
    );
    // Each orthophoto is drawn with the other country's (MapLayer.stackFor),
    // so either list covers both sides of the border.
    final croatianMaps = _buildBaseLayerSection(context.l10n.mapwCroatianMaps, [
      MapLayer.hrDof2023,
      MapLayer.hrDof2021,
      MapLayer.hrDof2019,
    ]);
    // Croatian users get their own maps and no Slovenian ones: those don't
    // cover Croatia.
    final sections = _croatianUi
        ? [croatianMaps, international]
        : [slovenian, croatianMaps, international];
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        for (final (i, section) in sections.indexed) ...[
          if (i > 0) const SizedBox(height: 16),
          section,
        ],
        const SizedBox(height: 24),
        // Download tiles button
        if (widget.onDownloadTiles != null)
          OutlinedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              widget.onDownloadTiles!();
            },
            icon: const Icon(Icons.download, size: 20),
            label: Text(
              context.l10n.mapwDownloadOffline,
              textAlign: TextAlign.center,
            ),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              side: BorderSide(
                color: Theme.of(context).colorScheme.primary,
                width: 1.5,
              ),
              textStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
              ),
            ),
          ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildBaseLayerSection(String title, List<MapLayer> layers) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
        ...layers.map((layer) => _buildBaseLayerCard(layer)),
      ],
    );
  }

  Widget _buildBaseLayerCard(MapLayer layer) {
    final isSelected = _selectedBaseLayer.type == layer.type;
    final colorScheme = Theme.of(context).colorScheme;
    // Large text gets the card's full width under the preview.
    final roomy = needsRoomyLayout(context);
    final description = Text(
      layerDescription(context.l10n, layer.type),
      style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(color: colorScheme.onSurfaceVariant),
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      // Selected: a light primary tint (like the sheet tiles), not the
      // reddish-brown primaryContainer.
      color: isSelected
          ? colorScheme.primary.withValues(alpha: 0.16)
          : colorScheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isSelected
            ? BorderSide(color: colorScheme.primary, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          setState(() {
            _selectedBaseLayer = layer;
          });
          widget.onBaseLayerChanged(layer);
        },
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  LayerPreview(
                    layers: [layer],
                    workerUrl: widget.workerUrl,
                    center: widget.center,
                    size: 64,
                    fallbackIcon: _getBaseLayerIcon(layer.type),
                  ),
                  const SizedBox(width: 16),
                  // Text
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          layer.name,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: isSelected
                                    ? colorScheme.onSurface
                                    : null,
                              ),
                        ),
                        if (!roomy) ...[const SizedBox(height: 2), description],
                      ],
                    ),
                  ),
                  // Check icon
                  if (isSelected)
                    Icon(
                      Icons.check_circle,
                      color: colorScheme.primary,
                      size: 28,
                    ),
                ],
              ),
              if (roomy) ...[const SizedBox(height: 8), description],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverlaysTab() => _buildCategoryList();

  /// Secondary action under the overlay list: import a KML/KMZ file. Outlined
  /// like the offline-download button so it doesn't outshine the layers.
  Widget _buildImportButton() {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 16),
      child: OutlinedButton.icon(
        onPressed: () {
          Navigator.pop(context);
          widget.onImportFile!();
        },
        icon: const Icon(Icons.file_upload, size: 20),
        label: Text(
          context.l10n.mapwImportGeodata,
          textAlign: TextAlign.center,
        ),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  /// What the parcel colours on the map mean. Colours mirror the polygon
  /// layers in map_tab.dart.
  Widget _buildLegend() {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final entries = <(Color, String)>[
      (Colors.green, l10n.mapwLegendOwnParcels),
      (const Color(0xFFD50000), l10n.mapwLegendCadastre),
      (const Color(0xFFE91E63), l10n.mapwLegendSelected),
      (theme.colorScheme.primary, l10n.mapwLegendPreview),
      (Colors.blue, l10n.mapwLegendSearched),
      (const Color(0xFFFFB300), l10n.mapwLegendAuctions),
    ];
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.mapwLegendTitle,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                for (final (color, label) in entries)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 16,
                        height: 12,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.25),
                          border: Border.all(color: color, width: 2),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(label, style: theme.textTheme.bodySmall),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryList() {
    final categories = MapLayer.overlaysByCategory.entries.where((entry) {
      final layers = entry.value.where((layer) {
        if (layer.isSlovenian && _croatianUi) return false;
        // Filter by search query
        if (_searchQuery.isNotEmpty &&
            !layer.name.toLowerCase().contains(_searchQuery)) {
          return false;
        }
        return layer.isLocalVector ||
            layer.resolveUrlTemplate(widget.workerUrl) != null;
      }).toList();
      return layers.isNotEmpty;
    }).toList();
    // In Croatian the DGU layers come first; in Slovenian they trail.
    if (_croatianUi) {
      final i = categories.indexWhere((e) => e.key == OverlayCategory.hrvatska);
      if (i > 0) categories.insert(0, categories.removeAt(i));
    }

    if (categories.isEmpty && _searchQuery.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.mapwNoResults,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        for (final entry in categories)
          _buildCategoryCard(entry.key, entry.value),
        _buildLegend(),
        if (widget.onImportFile != null) _buildImportButton(),
      ],
    );
  }

  Widget _buildCategoryCard(OverlayCategory category, List<MapLayer> layers) {
    final filteredLayers = layers.where((layer) {
      if (layer.isSlovenian && _croatianUi) return false;
      // Filter by search query
      if (_searchQuery.isNotEmpty &&
          !layer.name.toLowerCase().contains(_searchQuery)) {
        return false;
      }
      return layer.isLocalVector ||
          layer.resolveUrlTemplate(widget.workerUrl) != null;
    }).toList();

    // The Vlake (forest skid-road) overlay is not a WMS/tile MapLayer; it is a
    // developer-unlocked embedded layer surfaced here under Infrastruktura.
    final showVlakeTile =
        category == OverlayCategory.infrastruktura && widget.vlakeAvailable;
    final showPublicParcelTiles =
        category == OverlayCategory.posebno && widget.publicParcelsAvailable;
    final showAuctionsTile =
        category == OverlayCategory.posebno && widget.onAuctionsToggled != null;

    if (filteredLayers.isEmpty &&
        !showVlakeTile &&
        !showPublicParcelTiles &&
        !showAuctionsTile) {
      return const SizedBox.shrink();
    }

    final isExpanded = _expandedCategories[category] ?? false;
    final activeCount =
        filteredLayers
            .where((layer) => _selectedOverlays.contains(layer.type))
            .length +
        (showVlakeTile && _vlakeVisible ? 1 : 0) +
        (showAuctionsTile && _auctionsVisible ? 1 : 0) +
        (showPublicParcelTiles
            ? PublicOwnerCategory.values
                  .where(PublicParcelSettings.instance.isOn)
                  .length
            : 0);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          InkWell(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            onTap: () {
              setState(() {
                _expandedCategories[category] = !isExpanded;
              });
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Category icon
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _getCategoryIcon(category),
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Category name
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _categoryName(category),
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        if (activeCount > 0) ...[
                          const SizedBox(height: 2),
                          Text(
                            context.l10n.mapwActiveCount(activeCount),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  // Expand icon
                  Icon(
                    isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
          // Layers list
          if (isExpanded)
            Column(
              children: [
                ...filteredLayers.map((layer) => _buildOverlayTile(layer)),
                if (showVlakeTile) _buildVlakeTile(),
                if (showAuctionsTile) _buildAuctionsTile(),
                if (showPublicParcelTiles) _buildPublicParcelTiles(),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildPublicParcelTiles() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              context.l10n.mapwPublicParcels,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ),
        for (final cat in PublicOwnerCategory.values)
          _buildPublicParcelTile(cat),
      ],
    );
  }

  Widget _buildPublicParcelTile(PublicOwnerCategory category) {
    final isActive = PublicParcelSettings.instance.isOn(category);

    void toggle() async {
      await PublicParcelSettings.instance.setOn(category, !isActive);
      if (!mounted) return;
      setState(() {});
      widget.onPublicParcelsChanged?.call();
    }

    return InkWell(
      onTap: toggle,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            SizedBox(
              width: 40,
              height: 40,
              child: Checkbox(
                value: isActive,
                onChanged: (_) => toggle(),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(width: 12),
            CircleAvatar(radius: 8, backgroundColor: category.color),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                category.label,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Court auctions layer: pins on parcels currently up for auction.
  Widget _buildAuctionsTile() {
    void toggle() {
      setState(() => _auctionsVisible = !_auctionsVisible);
      widget.onAuctionsToggled?.call(_auctionsVisible);
    }

    return InkWell(
      onTap: toggle,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            SizedBox(
              width: 40,
              height: 40,
              child: Checkbox(
                value: _auctionsVisible,
                onChanged: (_) => toggle(),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.auctionLayer,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: _auctionsVisible
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    context.l10n.auctionLayerHint,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.gavel, color: Color(0xFFFFB300)),
          ],
        ),
      ),
    );
  }

  /// Special overlay tile for the developer-unlocked Vlake layer.
  Widget _buildVlakeTile() {
    void toggle() {
      setState(() => _vlakeVisible = !_vlakeVisible);
      widget.onVlakeToggled?.call(_vlakeVisible);
    }

    return InkWell(
      onTap: toggle,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            SizedBox(
              width: 40,
              height: 40,
              child: Checkbox(
                value: _vlakeVisible,
                onChanged: (_) => toggle(),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Gozdne vlake',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: _vlakeVisible
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    context.l10n.mapwVlakeHint,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverlayTile(MapLayer layer) {
    final isActive = _selectedOverlays.contains(layer.type);

    return InkWell(
      onTap: () {
        setState(() {
          if (isActive) {
            _selectedOverlays.remove(layer.type);
          } else {
            _selectedOverlays.add(layer.type);
          }
        });
        widget.onOverlayToggled(layer.type);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // Checkbox
            SizedBox(
              width: 40,
              height: 40,
              child: Checkbox(
                value: isActive,
                onChanged: (_) {
                  setState(() {
                    if (isActive) {
                      _selectedOverlays.remove(layer.type);
                    } else {
                      _selectedOverlays.add(layer.type);
                    }
                  });
                  widget.onOverlayToggled(layer.type);
                },
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Layer info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    layer.name,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: isActive
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                  ...[
                    const SizedBox(height: 2),
                    Text(
                      layerDescription(context.l10n, layer.type),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getBaseLayerIcon(MapLayerType type) {
    switch (type) {
      case MapLayerType.openStreetMap:
        return Icons.map;
      case MapLayerType.openTopoMap:
      case MapLayerType.esriTopoMap:
      case MapLayerType.dtk50:
      case MapLayerType.ttn:
        return Icons.terrain;
      case MapLayerType.esriWorldImagery:
        return Icons.satellite_alt;
      case MapLayerType.ortofoto:
      case MapLayerType.ortofoto2023:
      case MapLayerType.ortofoto2022:
      case MapLayerType.hrDof2023:
      case MapLayerType.hrDof2021:
      case MapLayerType.hrDof2019:
        return Icons.image;
      case MapLayerType.dofIr:
        return Icons.gradient;
      case MapLayerType.dmr:
      case MapLayerType.lidar:
        return Icons.view_in_ar;
      default:
        return Icons.layers;
    }
  }

  String _categoryName(OverlayCategory category) {
    final l10n = context.l10n;
    switch (category) {
      case OverlayCategory.administrativno:
        return l10n.mapwCatAdministrativno;
      case OverlayCategory.infrastruktura:
        return l10n.mapwCatInfrastruktura;
      case OverlayCategory.teren:
        return l10n.mapwCatTeren;
      case OverlayCategory.gozdnoGospodarstvo:
        return l10n.mapwCatGozdnoGospodarstvo;
      case OverlayCategory.zavarovanaObmocja:
        return l10n.mapwCatZavarovanaObmocja;
      case OverlayCategory.nevarnostiInSkode:
        return l10n.mapwCatNevarnostiInSkode;
      case OverlayCategory.funkcijeGozda:
        return l10n.mapwCatFunkcijeGozda;
      case OverlayCategory.posebno:
        return l10n.mapwCatPosebno;
      case OverlayCategory.hrvatska:
        return l10n.mapwCatHrvatska;
    }
  }

  IconData _getCategoryIcon(OverlayCategory category) {
    switch (category) {
      case OverlayCategory.administrativno:
        return Icons.location_city;
      case OverlayCategory.infrastruktura:
        return Icons.route;
      case OverlayCategory.teren:
        return Icons.landscape;
      case OverlayCategory.gozdnoGospodarstvo:
        return Icons.park;
      case OverlayCategory.zavarovanaObmocja:
        return Icons.nature;
      case OverlayCategory.nevarnostiInSkode:
        return Icons.warning;
      case OverlayCategory.funkcijeGozda:
        return Icons.eco;
      case OverlayCategory.posebno:
        return Icons.pets;
      case OverlayCategory.hrvatska:
        return Icons.flag_outlined;
    }
  }
}
