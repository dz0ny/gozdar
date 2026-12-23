import 'package:flutter_test/flutter_test.dart';
import 'package:gozdar/models/map_layer.dart';
import 'package:gozdar/models/map_mode.dart';
import 'package:gozdar/services/map_preferences_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const border = MapLayerType.drzavnaMeja;

  test('the state border is on in every mode by default', () async {
    for (final mode in MapMode.values) {
      expect(mode.defaultOverlays, contains(border), reason: mode.name);
    }
    expect(
      MapMode.pregled.defaultsFor(croatian: true).overlays,
      contains(border),
    );
    SharedPreferences.setMockInitialValues({});
    final fresh = await MapPreferencesService().loadAll();
    expect(fresh.overlays, contains(border));
  });

  test('saved layers get the border once; turned off it stays off', () async {
    final service = MapPreferencesService();
    const off = <MapMode, ModeLayers>{
      MapMode.pregled: (
        base: MapLayerType.ortofoto,
        overlays: {MapLayerType.kataster},
      ),
      MapMode.teren: (base: MapLayerType.lidar, overlays: {MapLayerType.vode}),
    };
    SharedPreferences.setMockInitialValues({
      'map_mode': 'teren',
      'map_overlays': ['vode'],
      'map_mode_layers_v2': MapPreferencesService.encodeModeLayers(off),
    });

    await service.loadAll();
    final updated = await service.loadAll();
    expect(updated.overlays, {MapLayerType.vode, border});
    for (final layers in updated.modeLayers.values) {
      expect(layers.overlays, contains(border));
    }

    await service.saveModes(MapMode.teren, off);
    await service.saveOverlays({MapLayerType.vode});
    final later = await service.loadAll();
    expect(later.overlays, {MapLayerType.vode});
    expect(later.modeLayers[MapMode.pregled]!.overlays, {
      MapLayerType.kataster,
    });
  });
}
