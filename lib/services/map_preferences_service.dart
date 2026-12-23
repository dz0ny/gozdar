import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/map_layer.dart';
import '../models/map_mode.dart';

/// Service to persist map state (position, zoom, rotation, layers)
class MapPreferencesService {
  static const String _keyLatitude = 'map_latitude';
  static const String _keyLongitude = 'map_longitude';
  static const String _keyZoom = 'map_zoom';
  static const String _keyRotation = 'map_rotation';
  static const String _keyBaseLayer = 'map_base_layer';
  static const String _keyOverlays = 'map_overlays';
  static const String _keyWorkerUrl = 'map_worker_url';
  static const String _keyMode = 'map_mode';
  static const String _keyModeLayers = 'map_mode_layers_v2';

  /// Set once roads were added to a Pregled saved before they were in it.
  static const String _keyRoadsInPregled = 'map_roads_in_pregled';

  /// Set once the state border was turned on in layers saved before it was
  /// a default.
  static const String _keyBorderShown = 'map_border_shown';

  static const freshOverlays = {
    MapLayerType.kataster,
    MapLayerType.katasterNazivi,
    MapLayerType.drzavnaMeja,
  };

  // Default proxy URL
  static const String defaultWorkerUrl =
      'https://gozdar-proxy.dz0ny.workers.dev';

  // Default values (Ljubljana, Slovenia)
  static const double defaultLatitude = 46.0569;
  static const double defaultLongitude = 14.5058;
  static const double defaultZoom = 13.0;
  static const double defaultRotation = 0.0;

  /// Save map position
  Future<void> savePosition(double latitude, double longitude) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyLatitude, latitude);
    await prefs.setDouble(_keyLongitude, longitude);
  }

  /// Save map zoom level
  Future<void> saveZoom(double zoom) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyZoom, zoom);
  }

  /// Save map rotation
  Future<void> saveRotation(double rotation) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyRotation, rotation);
  }

  /// Save base layer type
  Future<void> saveBaseLayer(MapLayerType layerType) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyBaseLayer, layerType.name);
  }

  /// Save enabled overlay layers
  Future<void> saveOverlays(Set<MapLayerType> overlays) async {
    final prefs = await SharedPreferences.getInstance();
    final overlayNames = overlays.map((e) => e.name).toList();
    await prefs.setStringList(_keyOverlays, overlayNames);
  }

  /// Save the current [mode] and what each mode shows.
  Future<void> saveModes(MapMode mode, Map<MapMode, ModeLayers> layers) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyMode, mode.name);
    await prefs.setString(_keyModeLayers, encodeModeLayers(layers));
  }

  /// JSON of [layers]: `{mode: {base: name, overlays: [names]}}`.
  static String encodeModeLayers(Map<MapMode, ModeLayers> layers) =>
      jsonEncode({
        for (final e in layers.entries)
          e.key.name: {
            'base': e.value.base.name,
            'overlays': [for (final o in e.value.overlays) o.name],
          },
      });

  /// Reads [encodeModeLayers] output; skips modes and layers it doesn't
  /// know, so a removed layer can't break loading.
  static Map<MapMode, ModeLayers> decodeModeLayers(String? json) {
    if (json == null || json.isEmpty) return {};
    try {
      final raw = jsonDecode(json);
      if (raw is! Map) return {};
      final result = <MapMode, ModeLayers>{};
      for (final entry in raw.entries) {
        final mode = MapMode.byName(entry.key as String?);
        final value = entry.value;
        if (mode == null || value is! Map) continue;
        final base = _layerType(value['base']);
        if (base == null || MapMode.baseLayerOf(base) == null) continue;
        final overlays = <MapLayerType>{
          for (final name in (value['overlays'] as List?) ?? const [])
            ?_layerType(name),
        };
        result[mode] = (base: base, overlays: overlays);
      }
      return result;
    } catch (_) {
      return {};
    }
  }

  /// Turns roads on in a saved Pregled.
  static void addRoadsToPregled(Map<MapMode, ModeLayers> layers) {
    final pregled = layers[MapMode.pregled];
    if (pregled == null) return;
    layers[MapMode.pregled] = (
      base: pregled.base,
      overlays: {...pregled.overlays, MapLayerType.glavneCeste},
    );
  }

  /// Turns the state border on in every saved mode.
  static void addBorder(Map<MapMode, ModeLayers> layers) {
    for (final e in layers.entries.toList()) {
      layers[e.key] = (
        base: e.value.base,
        overlays: {...e.value.overlays, MapLayerType.drzavnaMeja},
      );
    }
  }

  static MapLayerType? _layerType(Object? name) {
    for (final type in MapLayerType.values) {
      if (type.name == name) return type;
    }
    return null;
  }

  /// Save worker URL
  Future<void> saveWorkerUrl(String? url) async {
    final prefs = await SharedPreferences.getInstance();
    if (url == null || url.isEmpty) {
      await prefs.remove(_keyWorkerUrl);
    } else {
      await prefs.setString(_keyWorkerUrl, url);
    }
  }

  /// Save all map state at once
  Future<void> saveAll({
    required double latitude,
    required double longitude,
    required double zoom,
    required double rotation,
    required MapLayerType baseLayer,
    required Set<MapLayerType> overlays,
    String? workerUrl,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyLatitude, latitude);
    await prefs.setDouble(_keyLongitude, longitude);
    await prefs.setDouble(_keyZoom, zoom);
    await prefs.setDouble(_keyRotation, rotation);
    await prefs.setString(_keyBaseLayer, baseLayer.name);
    await prefs.setStringList(
      _keyOverlays,
      overlays.map((e) => e.name).toList(),
    );

    if (workerUrl == null || workerUrl.isEmpty) {
      await prefs.remove(_keyWorkerUrl);
    } else {
      await prefs.setString(_keyWorkerUrl, workerUrl);
    }
  }

  /// Load saved latitude
  Future<double> getLatitude() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_keyLatitude) ?? defaultLatitude;
  }

  /// Load saved longitude
  Future<double> getLongitude() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_keyLongitude) ?? defaultLongitude;
  }

  /// Load saved zoom level
  Future<double> getZoom() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_keyZoom) ?? defaultZoom;
  }

  /// Load saved rotation
  Future<double> getRotation() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_keyRotation) ?? defaultRotation;
  }

  /// Load saved base layer type
  Future<MapLayerType> getBaseLayer() async {
    final prefs = await SharedPreferences.getInstance();
    final layerName = prefs.getString(_keyBaseLayer);
    // Fresh install: the local orthophoto.
    if (layerName == null) return MapLayerType.ortofoto;

    try {
      return MapLayerType.values.firstWhere((e) => e.name == layerName);
    } catch (_) {
      return MapLayerType.ortofoto;
    }
  }

  /// Load saved overlay layers
  Future<Set<MapLayerType>> getOverlays() async {
    final prefs = await SharedPreferences.getInstance();
    // Check if overlays key exists - if not, it's a fresh install
    if (!prefs.containsKey(_keyOverlays)) {
      // Default overlays for fresh install: the cadastre and the state border
      return {...freshOverlays};
    }

    final overlayNames = prefs.getStringList(_keyOverlays) ?? [];

    final overlays = <MapLayerType>{};
    for (final name in overlayNames) {
      try {
        final type = MapLayerType.values.firstWhere((e) => e.name == name);
        overlays.add(type);
      } catch (_) {
        // Skip invalid overlay names
      }
    }
    return overlays;
  }

  /// Load saved worker URL
  Future<String> getWorkerUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyWorkerUrl) ?? defaultWorkerUrl;
  }

  /// Load all map state at once
  Future<MapState> loadAll() async {
    final prefs = await SharedPreferences.getInstance();

    final latitude = prefs.getDouble(_keyLatitude) ?? defaultLatitude;
    final longitude = prefs.getDouble(_keyLongitude) ?? defaultLongitude;
    final zoom = prefs.getDouble(_keyZoom) ?? defaultZoom;
    final rotation = prefs.getDouble(_keyRotation) ?? defaultRotation;

    final layerName = prefs.getString(_keyBaseLayer);
    MapLayerType baseLayer = MapLayerType.ortofoto;
    if (layerName != null) {
      try {
        baseLayer = MapLayerType.values.firstWhere((e) => e.name == layerName);
      } catch (_) {}
    }

    // Default overlays for fresh install: the cadastre and the state border
    Set<MapLayerType> overlays;
    if (!prefs.containsKey(_keyOverlays)) {
      overlays = {...freshOverlays};
    } else {
      final overlayNames = prefs.getStringList(_keyOverlays) ?? [];
      overlays = <MapLayerType>{};
      for (final name in overlayNames) {
        try {
          final type = MapLayerType.values.firstWhere((e) => e.name == name);
          overlays.add(type);
        } catch (_) {}
      }
    }

    final workerUrl = prefs.getString(_keyWorkerUrl) ?? defaultWorkerUrl;

    // Modes came later. Without a saved mode the map opens in Pregled with
    // the layers it showed before, so an update changes nothing on screen.
    final savedMode = MapMode.byName(prefs.getString(_keyMode));
    final mode = savedMode ?? MapMode.pregled;
    final modeLayers = decodeModeLayers(prefs.getString(_keyModeLayers));
    if (savedMode == null) {
      modeLayers[MapMode.pregled] = (base: baseLayer, overlays: {...overlays});
    }
    // Roads joined Pregled later: show them once in a Pregled saved before;
    // turning them off afterwards sticks.
    if (prefs.getBool(_keyRoadsInPregled) != true) {
      addRoadsToPregled(modeLayers);
      // Camera saves no longer persist this one-time layer change.
      await saveModes(mode, modeLayers);
      if (mode == MapMode.pregled) {
        overlays.add(MapLayerType.glavneCeste);
        await saveOverlays(overlays);
      }
      await prefs.setBool(_keyRoadsInPregled, true);
    }
    // The same for the state border, in every mode.
    if (prefs.getBool(_keyBorderShown) != true) {
      addBorder(modeLayers);
      overlays.add(MapLayerType.drzavnaMeja);
      await saveModes(mode, modeLayers);
      await saveOverlays(overlays);
      await prefs.setBool(_keyBorderShown, true);
    }

    return MapState(
      latitude: latitude,
      longitude: longitude,
      zoom: zoom,
      rotation: rotation,
      baseLayer: baseLayer,
      overlays: overlays,
      workerUrl: workerUrl,
      mode: mode,
      modeLayers: modeLayers,
    );
  }
}

/// Represents saved map state
class MapState {
  final double latitude;
  final double longitude;
  final double zoom;
  final double rotation;
  final MapLayerType baseLayer;
  final Set<MapLayerType> overlays;
  final String workerUrl;
  final MapMode mode;

  /// What each mode showed when last used; modes not used yet are missing.
  final Map<MapMode, ModeLayers> modeLayers;

  const MapState({
    required this.latitude,
    required this.longitude,
    required this.zoom,
    required this.rotation,
    required this.baseLayer,
    required this.overlays,
    required this.workerUrl,
    this.mode = MapMode.pregled,
    this.modeLayers = const {},
  });
}
