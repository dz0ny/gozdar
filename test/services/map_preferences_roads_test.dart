import 'package:flutter_test/flutter_test.dart';
import 'package:gozdar/models/map_layer.dart';
import 'package:gozdar/models/map_mode.dart';
import 'package:gozdar/services/map_preferences_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final saved = MapPreferencesService.encodeModeLayers({
    MapMode.pregled: (
      base: MapLayerType.ortofoto,
      overlays: {MapLayerType.kataster, MapLayerType.plastnice},
    ),
  });

  test('roads join a Pregled saved before them, once', () async {
    SharedPreferences.setMockInitialValues({
      'map_mode': 'pregled',
      'map_mode_layers_v2': saved,
    });
    final first = await MapPreferencesService().loadAll();
    expect(
      first.modeLayers[MapMode.pregled]!.overlays,
      contains(MapLayerType.glavneCeste),
    );
    expect(first.overlays, contains(MapLayerType.glavneCeste));

    final reopened = await MapPreferencesService().loadAll();
    expect(reopened.overlays, contains(MapLayerType.glavneCeste));
    expect(
      reopened.modeLayers[MapMode.pregled]!.overlays,
      contains(MapLayerType.glavneCeste),
    );

    // Turned off afterwards, they stay off.
    await MapPreferencesService().saveModes(MapMode.pregled, {
      MapMode.pregled: (
        base: MapLayerType.ortofoto,
        overlays: {MapLayerType.kataster},
      ),
    });
    final second = await MapPreferencesService().loadAll();
    expect(
      second.modeLayers[MapMode.pregled]!.overlays,
      isNot(contains(MapLayerType.glavneCeste)),
    );
  });

  test('roads are a Pregled default', () {
    expect(
      MapMode.pregled.defaultsFor(croatian: false).overlays,
      contains(MapLayerType.glavneCeste),
    );
  });
}
