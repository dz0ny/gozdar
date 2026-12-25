import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

import '../models/parcel.dart';
import '../models/map_layer.dart';
import '../services/location_settings.dart';
import '../services/tile_cache_service.dart';
import '../services/map_preferences_service.dart';
import '../widgets/state_border_layer.dart';
import '../l10n/l10n.dart';
import '../utils/haptics.dart';
import '../utils/text_fit.dart';
import '../widgets/numbered_dot.dart';

class ParcelEditor extends StatefulWidget {
  final Parcel? parcel;
  final void Function(Parcel)? onSave;

  const ParcelEditor({super.key, this.parcel, this.onSave});

  @override
  State<ParcelEditor> createState() => _ParcelEditorState();
}

class _ParcelEditorState extends State<ParcelEditor> {
  final MapController _mapController = MapController();
  final TextEditingController _nameController = TextEditingController();
  final TileCacheService _tileCacheService = TileCacheService();
  final String _workerUrl = MapPreferencesService.defaultWorkerUrl;

  List<LatLng> _polygon = [];
  MapLayer _currentBaseLayer = MapLayer.esriWorldImagery;
  final Set<MapLayerType> _activeOverlays = {};
  bool _isDrawing = true;
  ForestType _forestType = ForestType.mixed;

  // Default center (Slovenia)
  static const LatLng _defaultCenter = LatLng(46.0569, 14.5058);
  static const double _defaultZoom = 15.0;

  @override
  void initState() {
    super.initState();
    if (widget.parcel != null) {
      _nameController.text = widget.parcel!.name;
      _polygon = List.from(widget.parcel!.polygon);
      _forestType = widget.parcel!.forestType;
      _isDrawing = false;
      // The camera starts on the polygon via MapOptions.initialCameraFit (see
      // _initialCameraFit). Don't fit again after the first frame: that
      // two-step start (zoom 15, then the fit zoom) made flutter_map prune
      // and re-create the visible tiles while they were still loading. The
      // aborted requests resolve to a transparent tile, and the re-created
      // tiles share that same pending image (the image cache keys tiles by
      // URL), so the editor showed an empty grey map until a zoom change
      // asked for new URLs.
    } else {
      _centerOnGps();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _centerOnGps() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return;
      }

      if (permission == LocationPermission.deniedForever) return;

      final position = await Geolocator.getCurrentPosition(
        locationSettings: GozdarLocationSettings.currentPosition,
      );
      final targetZoom = _defaultZoom.clamp(7.0, MapLayer.appMaxZoom);
      _mapController.move(
        LatLng(position.latitude, position.longitude),
        targetZoom,
      );
    } catch (e) {
      // Silently fail - just use default center
    }
  }

  /// Closest zoom to fit the outline to: no deeper than the base layer has
  /// real tiles for.
  double get _fitMaxZoom =>
      math.min(18, _currentBaseLayer.nativeMaxZoom).toDouble();

  /// Camera fit for opening an existing outline (two or more points).
  CameraFit? get _initialCameraFit {
    if (widget.parcel == null || _polygon.length < 2) return null;
    return CameraFit.bounds(
      bounds: LatLngBounds.fromPoints(_polygon),
      padding: const EdgeInsets.all(60),
      maxZoom: _fitMaxZoom,
    );
  }

  /// Fit map to show all polygon points
  void _fitToPolygonBounds() {
    if (_polygon.isEmpty) return;

    if (_polygon.length == 1) {
      // Single point - just center on it
      _mapController.move(_polygon.first, 17.0);
      return;
    }

    // Calculate bounds from all points
    double minLat = _polygon.first.latitude;
    double maxLat = _polygon.first.latitude;
    double minLng = _polygon.first.longitude;
    double maxLng = _polygon.first.longitude;

    for (final point in _polygon) {
      if (point.latitude < minLat) minLat = point.latitude;
      if (point.latitude > maxLat) maxLat = point.latitude;
      if (point.longitude < minLng) minLng = point.longitude;
      if (point.longitude > maxLng) maxLng = point.longitude;
    }

    final bounds = LatLngBounds(LatLng(minLat, minLng), LatLng(maxLat, maxLng));

    try {
      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: bounds,
          padding: const EdgeInsets.all(60),
          maxZoom: _fitMaxZoom,
        ),
      );
    } catch (e) {
      debugPrint('Error fitting map to polygon bounds: $e');
    }
  }

  void _addPoint(LatLng point) {
    if (!_isDrawing) return;
    Haptics.select();
    setState(() {
      _polygon.add(point);
    });
  }

  void _removeLastPoint() {
    if (_polygon.isEmpty) return;
    setState(() {
      _polygon.removeLast();
    });
  }

  void _clearPolygon() {
    setState(() {
      _polygon.clear();
      _isDrawing = true;
    });
  }

  void _finishDrawing() {
    if (_polygon.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.parcelEditorNeedThreePoints)),
      );
      return;
    }
    setState(() {
      _isDrawing = false;
    });
  }

  void _saveParcel() {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.parcelEditorNameRequired)),
      );
      return;
    }

    if (_polygon.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.parcelEditorNeedThreePoints)),
      );
      return;
    }

    // When editing, copy the existing parcel so all other fields (owner,
    // notes, cadastral, wood tracking, point names) survive. Only build a
    // fresh Parcel for the create case.
    final parcel = widget.parcel != null
        ? widget.parcel!.copyWith(
            name: _nameController.text.trim(),
            polygon: _polygon,
            forestType: _forestType,
          )
        : Parcel(
            name: _nameController.text.trim(),
            polygon: _polygon,
            forestType: _forestType,
          );

    widget.onSave?.call(parcel);
    context.pop();
  }

  void _switchBaseLayer(MapLayer newLayer) {
    final currentCenter = _mapController.camera.center;
    final currentZoom = _mapController.camera.zoom;
    final newZoom = currentZoom.clamp(7.0, MapLayer.appMaxZoom);

    setState(() {
      _currentBaseLayer = newLayer;
    });

    if (newZoom != currentZoom) {
      final currentRotation = _mapController.camera.rotation;
      Future.microtask(() {
        if (mounted) {
          _mapController.moveAndRotate(currentCenter, newZoom, currentRotation);
        }
      });
    }
  }

  void _showLayerSelector() {
    showModalBottomSheet(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    context.l10n.parcelEditorBaseLayer,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                const Divider(height: 1),
                RadioGroup<MapLayerType>(
                  groupValue: _currentBaseLayer.type,
                  onChanged: (value) {
                    if (value != null) {
                      final layer = MapLayer.baseLayers.firstWhere(
                        (l) => l.type == value,
                      );
                      _switchBaseLayer(layer);
                      setModalState(() {});
                    }
                  },
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: MapLayer.baseLayers
                        .map(
                          (layer) => RadioListTile<MapLayerType>(
                            value: layer.type,
                            title: Text(layer.name),
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    context.l10n.parcelEditorOverlayLayers,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                const Divider(height: 1),
                ...MapLayer.overlayLayers.map(
                  (layer) => CheckboxListTile(
                    value: _activeOverlays.contains(layer.type),
                    onChanged: (value) {
                      setState(() {
                        if (value == true) {
                          _activeOverlays.add(layer.type);
                        } else {
                          _activeOverlays.remove(layer.type);
                        }
                      });
                      setModalState(() {});
                    },
                    title: Text(layer.name),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTileLayerForLayer(MapLayer layer, {LatLngBounds? tileBounds}) {
    final urlTemplate = layer.resolveUrlTemplate(_workerUrl);
    if (urlTemplate == null) {
      throw StateError('Layer ${layer.type.name} requires a worker URL');
    }

    return TileLayer(
      urlTemplate: urlTemplate,
      maxZoom: MapLayer.appMaxZoom,
      maxNativeZoom: layer.nativeMaxZoom,
      minZoom: layer.firstTileZoom,
      tileBounds: tileBounds,
      tileProvider: _tileCacheService.getGeneralTileProvider(),
      userAgentPackageName: 'dev.dz0ny.gozdar',
      errorTileCallback: (tile, error, stackTrace) {
        debugPrint(
          'TILE ERROR [editor ${layer.type.name}] '
          '${tile.coordinates.z}/${tile.coordinates.x}/${tile.coordinates.y}: '
          '$error',
        );
      },
    );
  }

  List<Widget> _buildOverlayLayers() {
    return MapLayer.overlayLayers
        .where((layer) => _activeOverlays.contains(layer.type))
        .where((layer) => !layer.isLocalVector)
        .map((layer) => _buildTileLayerForLayer(layer))
        .toList();
  }

  /// Bottom-bar buttons: tighter padding so three labelled buttons fit.
  static final ButtonStyle _compactButton = ButtonStyle(
    padding: WidgetStateProperty.all(const EdgeInsets.symmetric(horizontal: 4)),
  );

  /// Whether all labels of the three drawing buttons fit side by side on a
  /// screen of [width]; otherwise [_stackedControls] is used.
  bool _controlsFit(BuildContext context, double width) {
    final l10n = context.l10n;
    // Margins of the card, its padding and the two gaps between the buttons.
    final button = (width - 32 - 8 - 16 - 8) / 3;
    // The button's padding, the icon and the gap after it.
    final label = button - 8 - 18 - 8;
    return [
      l10n.logsUndo,
      l10n.parcelEditorClear,
      l10n.commonDone,
      l10n.commonEdit,
    ].every(
      (t) => textFits(
        context,
        t,
        style: Theme.of(context).textTheme.labelLarge,
        width: label,
      ),
    );
  }

  /// Numbered vertex markers when there is room for the numbers (zoomed in
  /// and vertices at least [_minLabelSpacing] px apart); small dots
  /// otherwise, so dense outlines don't turn into unreadable stacks.
  static const double _minLabelSpacing = 24;
  static const double _minLabelZoom = 17;

  bool _roomForNumbers(MapCamera camera, double scale) {
    if (camera.zoom < _minLabelZoom) return false;
    if (_polygon.length < 2) return true;
    final points = [for (final p in _polygon) camera.latLngToScreenOffset(p)];
    // Neighbours along the outline (closing edge included) are where the
    // markers pile up; O(n) keeps this cheap on every camera move.
    for (var i = 0; i < points.length; i++) {
      final next = points[(i + 1) % points.length];
      if ((points[i] - next).distance < _minLabelSpacing * scale) {
        return false;
      }
    }
    return true;
  }

  Widget _buildVertexMarkers(BuildContext context) {
    final scale = mapMarkerScale(context);
    final showNumbers = _roomForNumbers(MapCamera.of(context), scale);
    final size = (showNumbers ? 30.0 : 14.0) * scale;
    return MarkerLayer(
      markers: _polygon.asMap().entries.map((entry) {
        final index = entry.key;
        final point = entry.value;
        final isFirst = index == 0;
        final isLast = index == _polygon.length - 1;
        // Dark enough for the white numbers.
        final color = isFirst
            ? Colors.green.shade900
            : isLast
            ? Colors.deepOrange.shade900
            : Colors.green.shade800;
        // The last point stays a full-size tap target while drawing (tap
        // removes it).
        final markerSize = isLast && _isDrawing ? 30.0 * scale : size;
        final dotSize = isLast && _isDrawing && !showNumbers
            ? 18.0 * scale
            : size;

        return Marker(
          point: point,
          width: markerSize,
          height: markerSize,
          child: GestureDetector(
            onTap: () {
              if (isLast && _isDrawing) {
                _removeLastPoint();
              }
            },
            child: Center(
              child: showNumbers
                  ? NumberedDot(
                      number: index + 1,
                      color: color,
                      size: 30,
                      fontSize: 12,
                    )
                  : Container(
                      width: dotSize,
                      height: dotSize,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                    ),
            ),
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Calculate area preview
    final areaPreview = _polygon.length >= 3
        ? Parcel(name: '', polygon: _polygon).areaFormatted
        : '---';

    final roomy = needsRoomyLayout(context);
    final stacked = !_controlsFit(context, MediaQuery.sizeOf(context).width);
    final area = Text(
      context.l10n.parcelEditorArea(areaPreview),
      style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(fontWeight: FontWeight.bold),
    );
    final form = Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: roomy
            ? CrossAxisAlignment.stretch
            : CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: context.l10n.parcelEditorNameLabel,
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.label),
            ),
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 12),
          SegmentedButton<ForestType>(
            direction: roomy ? Axis.vertical : Axis.horizontal,
            // The default pill cuts into the labels when stacked.
            style: roomy
                ? SegmentedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  )
                : null,
            segments: [
              ButtonSegment(
                value: ForestType.deciduous,
                label: Text(context.l10n.parcelForestTypeDeciduous),
                icon: const Icon(Icons.nature),
              ),
              ButtonSegment(
                value: ForestType.mixed,
                label: Text(context.l10n.parcelForestTypeMixedShort),
                icon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.nature, size: 16, color: Colors.green.shade600),
                    Icon(Icons.park, size: 16, color: Colors.green.shade800),
                  ],
                ),
              ),
              ButtonSegment(
                value: ForestType.coniferous,
                label: Text(context.l10n.parcelForestTypeConiferous),
                icon: const Icon(Icons.park),
              ),
            ],
            selected: {_forestType},
            onSelectionChanged: (Set<ForestType> selection) {
              setState(() {
                _forestType = selection.first;
              });
            },
          ),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.parcel == null
              ? context.l10n.parcelEditorAddTitle
              : context.l10n.parcelEditorEditTitle,
        ),
        actions: [
          IconButton(icon: const Icon(Icons.check), onPressed: _saveParcel),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) => Column(
          children: [
            if (roomy)
              // The map keeps most of the height; the fields and the hint
              // scroll, the area stays in view.
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: constraints.maxHeight / 3,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      form,
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: _hint(context),
                      ),
                    ],
                  ),
                ),
              )
            else
              form,

            // Info bar
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: roomy
                  ? area
                  : Row(
                      children: [
                        Expanded(child: _hint(context)),
                        const SizedBox(width: 8),
                        area,
                      ],
                    ),
            ),

            // Map
            Expanded(
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      crs: const Epsg3857(),
                      initialCenter: widget.parcel?.center ?? _defaultCenter,
                      initialZoom: _polygon.length == 1 ? 17.0 : _defaultZoom,
                      initialCameraFit: _initialCameraFit,
                      // Theme surface rather than the default light grey while
                      // tiles load.
                      backgroundColor: Theme.of(context).colorScheme.surface,
                      minZoom: 7.0,
                      maxZoom: MapLayer.appMaxZoom,
                      onTap: (tapPosition, point) => _addPoint(point),
                    ),
                    children: [
                      // With the neighbouring country's orthophoto, as on the map.
                      for (final layer in MapLayer.stackFor(_currentBaseLayer))
                        if (layer == _currentBaseLayer)
                          _buildTileLayerForLayer(layer)
                        else if (layer.resolveUrlTemplate(_workerUrl) != null)
                          _buildTileLayerForLayer(
                            layer,
                            tileBounds: layer.orthoCoverage,
                          ),
                      ..._buildOverlayLayers(),
                      if (_activeOverlays.contains(MapLayerType.drzavnaMeja))
                        const StateBorderLayer(),

                      // Draw polygon
                      if (_polygon.length >= 3)
                        PolygonLayer(
                          polygons: [
                            Polygon(
                              points: _polygon,
                              color: Colors.green.withValues(alpha: 0.3),
                              borderColor: Colors.green,
                              borderStrokeWidth: 2.0,
                            ),
                          ],
                        ),

                      // Draw lines between points
                      if (_polygon.length >= 2)
                        PolylineLayer(
                          polylines: [
                            Polyline(
                              points: _polygon,
                              color: Colors.green,
                              strokeWidth: 2.0,
                            ),
                          ],
                        ),

                      // Vertex markers; the Builder reads MapCamera so they
                      // rebuild (numbers vs dots) as the camera moves.
                      Builder(builder: _buildVertexMarkers),

                      RichAttributionWidget(
                        attributions: [
                          TextSourceAttribution(_currentBaseLayer.attribution),
                        ],
                      ),
                    ],
                  ),

                  // Layer switcher and zoom controls
                  Positioned(
                    top: 16,
                    right: 16,
                    // Side by side with large text: the drawing card is taller.
                    child: Flex(
                      direction: stacked ? Axis.horizontal : Axis.vertical,
                      children: [
                        Material(
                          elevation: 4,
                          borderRadius: BorderRadius.circular(8),
                          child: InkWell(
                            onTap: _showLayerSelector,
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.layers, size: 24),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8, height: 8),
                        // Fit to bounds button (show all points)
                        if (_polygon.isNotEmpty)
                          Material(
                            elevation: 4,
                            borderRadius: BorderRadius.circular(8),
                            child: InkWell(
                              onTap: _fitToPolygonBounds,
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).cardColor,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.fit_screen, size: 24),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  // Drawing controls
                  Positioned(
                    bottom: 16,
                    left: 16,
                    right: 16,
                    child: Card(
                      child: Padding(
                        padding: EdgeInsets.all(stacked ? 12 : 8),
                        child: stacked
                            ? _stackedControls(context)
                            : Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      style: _compactButton,
                                      onPressed: _polygon.isEmpty
                                          ? null
                                          : _removeLastPoint,
                                      icon: const Icon(Icons.undo, size: 18),
                                      label: Text(
                                        context.l10n.logsUndo,
                                        maxLines: 1,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      style: _compactButton,
                                      onPressed: _polygon.isEmpty
                                          ? null
                                          : _clearPolygon,
                                      icon: const Icon(Icons.clear, size: 18),
                                      label: Text(
                                        context.l10n.parcelEditorClear,
                                        maxLines: 1,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: _isDrawing
                                        ? FilledButton.icon(
                                            style: _compactButton,
                                            onPressed: _polygon.length >= 3
                                                ? _finishDrawing
                                                : null,
                                            icon: const Icon(
                                              Icons.check,
                                              size: 18,
                                            ),
                                            label: Text(
                                              context.l10n.commonDone,
                                              maxLines: 1,
                                            ),
                                          )
                                        : FilledButton.icon(
                                            style: _compactButton,
                                            onPressed: () => setState(
                                              () => _isDrawing = true,
                                            ),
                                            icon: const Icon(
                                              Icons.edit,
                                              size: 18,
                                            ),
                                            label: Text(
                                              context.l10n.commonEdit,
                                              maxLines: 1,
                                            ),
                                          ),
                                  ),
                                ],
                              ),
                      ),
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

  /// What to do next, with a coloured icon.
  Widget _hint(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(
        _isDrawing ? Icons.touch_app : Icons.check_circle,
        size: 20,
        color: _isDrawing ? Colors.orange : Colors.green,
      ),
      const SizedBox(width: 8),
      Flexible(
        child: Text(
          _isDrawing
              ? context.l10n.parcelEditorTapToAdd(_polygon.length)
              : context.l10n.parcelEditorDrawingDone,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    ],
  );

  /// The drawing buttons with large text: the main one across the card with
  /// its label, the other two as icons under it.
  Widget _stackedControls(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      FilledButton(
        style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
        onPressed: !_isDrawing
            ? () => setState(() => _isDrawing = true)
            : _polygon.length >= 3
            ? _finishDrawing
            : null,
        child: Text(
          _isDrawing ? context.l10n.commonDone : context.l10n.commonEdit,
          textAlign: TextAlign.center,
        ),
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          for (final (i, (icon, label, onTap)) in [
            (Icons.undo, context.l10n.logsUndo, _removeLastPoint),
            (Icons.clear, context.l10n.parcelEditorClear, _clearPolygon),
          ].indexed) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: IconButton.outlined(
                tooltip: label,
                iconSize: 28,
                constraints: const BoxConstraints(minHeight: 48),
                onPressed: _polygon.isEmpty ? null : onTap,
                icon: Icon(icon),
              ),
            ),
          ],
        ],
      ),
    ],
  );
}
