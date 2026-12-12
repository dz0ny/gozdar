import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gozdar/db/app_database.dart';
import 'package:gozdar/models/map_layer.dart';
import 'package:gozdar/models/map_mode.dart';
import 'package:gozdar/providers/map_provider.dart';
import 'package:gozdar/providers/service_providers.dart';
import 'package:gozdar/services/database_service.dart';
import 'package:gozdar/services/map_preferences_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MapMode', () {
    for (final mode in MapMode.values) {
      test('${mode.name} offers what it turns on', () {
        expect(mode.bases.map((l) => l.type), contains(mode.defaultBase));
        expect(
          mode.overlays.map((l) => l.type),
          containsAll(mode.defaultOverlays),
        );
        expect(mode.bases.every((l) => !l.isOverlay), isTrue);
        expect(mode.overlays.every((l) => l.isOverlay), isTrue);
        for (final l in [...mode.bases, ...mode.overlays]) {
          expect(MapLayer.allLayers, contains(l), reason: l.name);
        }
      });
    }

    test('the Croatian UI gets no Slovenian maps', () {
      final modes = MapMode.valuesFor(croatian: true);
      expect(modes, isNot(contains(MapMode.varstvo)));
      for (final mode in modes) {
        final layers = [
          ...mode.basesFor(croatian: true),
          ...mode.overlaysFor(croatian: true),
        ];
        expect(layers.where((l) => l.isSlovenian), isEmpty, reason: mode.name);
        final d = mode.defaultsFor(croatian: true);
        expect(
          mode.basesFor(croatian: true).map((l) => l.type),
          contains(d.base),
          reason: mode.name,
        );
        expect(
          MapLayer.allLayers.where(
            (l) => d.overlays.contains(l.type) && l.isSlovenian,
          ),
          isEmpty,
          reason: mode.name,
        );
      }
      expect(
        MapMode.parcele.defaultsFor(croatian: true).overlays,
        contains(MapLayerType.hrKatasterNazivi),
      );
    });

    test('mode layers survive a save and load', () {
      final layers = <MapMode, ModeLayers>{
        MapMode.teren: (
          base: MapLayerType.lidar,
          overlays: {MapLayerType.plastnice, MapLayerType.vode},
        ),
      };
      final json = MapPreferencesService.encodeModeLayers(layers);
      final back = MapPreferencesService.decodeModeLayers(json);
      expect(back[MapMode.teren]!.base, MapLayerType.lidar);
      expect(back[MapMode.teren]!.overlays, {
        MapLayerType.plastnice,
        MapLayerType.vode,
      });
    });

    test('unknown modes and layers are skipped', () {
      final back = MapPreferencesService.decodeModeLayers(
        '{"teren":{"base":"lidar","overlays":["plastnice","gone"]},'
        '"old":{"base":"lidar","overlays":[]},'
        '"parcele":{"base":"kataster","overlays":[]}}',
      );
      expect(back.keys, [MapMode.teren]);
      expect(back[MapMode.teren]!.overlays, {MapLayerType.plastnice});
      expect(MapPreferencesService.decodeModeLayers('nope'), isEmpty);
    });
  });

  group('MapNotifier modes', () {
    final service = DatabaseService();
    late ProviderContainer container;

    Future<MapNotifier> open(Map<String, Object> prefs) async {
      SharedPreferences.setMockInitialValues(prefs);
      service.setDatabaseForTesting(AppDatabase(NativeDatabase.memory()));
      container = ProviderContainer(
        overrides: [databaseServiceProvider.overrideWithValue(service)],
      );
      final notifier = container.read(mapNotifierProvider.notifier);
      for (var i = 0; i < 50 && !notifier.isPreferencesLoaded; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      expect(notifier.isPreferencesLoaded, isTrue);
      return notifier;
    }

    tearDown(() async {
      // Let the loads build() started and the last save finish.
      await Future<void>.delayed(const Duration(milliseconds: 100));
      container.dispose();
      await service.resetForTesting();
    });

    test('an install from before modes keeps its layers in Pregled', () async {
      final notifier = await open({
        'map_base_layer': 'dofIr',
        'map_overlays': ['sestoji'],
      });
      expect(notifier.mode, MapMode.pregled);
      expect(notifier.currentBaseLayer, MapLayer.dofIr);
      expect(notifier.activeOverlays, {
        MapLayerType.sestoji,
        ...MapLayer.localOnly,
      });

      notifier.switchMode(MapMode.teren);
      notifier.switchMode(MapMode.pregled);
      expect(notifier.currentBaseLayer, MapLayer.dofIr);
      expect(notifier.activeOverlays, {
        MapLayerType.sestoji,
        ...MapLayer.localOnly,
      });
    });

    test('a mode remembers changes and reset restores defaults', () async {
      final notifier = await open({});
      notifier.switchMode(MapMode.teren);
      expect(notifier.currentBaseLayer, MapLayer.dtk50);
      expect(notifier.activeOverlays, {
        ...MapMode.teren.defaultOverlays,
        ...MapLayer.localOnly,
      });

      notifier.setBaseLayer(MapLayer.lidar);
      notifier.setOverlayActive(MapLayerType.vode, true);
      notifier.switchMode(MapMode.parcele);
      expect(notifier.currentBaseLayer, MapLayer.ortofoto);

      notifier.switchMode(MapMode.teren);
      expect(notifier.currentBaseLayer, MapLayer.lidar);
      expect(notifier.activeOverlays, contains(MapLayerType.vode));

      notifier.resetMode();
      expect(notifier.currentBaseLayer, MapLayer.dtk50);
      expect(notifier.activeOverlays, {
        ...MapMode.teren.defaultOverlays,
        ...MapLayer.localOnly,
      });
    });

    test('the local cadastre stays on', () async {
      final notifier = await open({});
      notifier.setOverlayActive(MapLayerType.kataster, false);
      notifier.toggleOverlay(MapLayerType.katasterNazivi);
      notifier.switchMode(MapMode.teren);
      expect(notifier.activeOverlays, containsAll(MapLayer.localOnly));
    });

    test('mode and its layers are restored after a restart', () async {
      var notifier = await open({});
      notifier.switchMode(MapMode.varstvo);
      notifier.setOverlayActive(MapLayerType.sestoji, true);
      // Let the save finish.
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final prefs = await SharedPreferences.getInstance();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final saved = {for (final k in prefs.getKeys()) k: prefs.get(k)!};
      container.dispose();
      await service.resetForTesting();

      notifier = await open(
        saved.map((k, v) => MapEntry(k, v is List ? v.cast<String>() : v)),
      );
      expect(notifier.mode, MapMode.varstvo);
      expect(notifier.activeOverlays, contains(MapLayerType.sestoji));
    });
  });
}
