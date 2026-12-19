import 'dart:io';

import 'package:flutter/widgets.dart' show FileImage, ResizeImagePolicy, Size;
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gozdar/models/map_layer.dart';
import 'package:gozdar/services/region_locator.dart';
import 'package:gozdar/services/tile_cache_service.dart';
import 'package:gozdar/widgets/map_layer_renderer.dart';
import 'package:gozdar/widgets/parcel_map_preview.dart';
import 'package:latlong2/latlong.dart';

LatLngBounds around(double lat, double lng, [double d = 0.02]) =>
    LatLngBounds(LatLng(lat - d, lng - d), LatLng(lat + d, lng + d));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final regions = RegionLocator.instance;
  setUpAll(regions.ensureLoaded);

  setUpAll(() async {
    final dir = await Directory.systemTemp.createTemp('renderer-test-');
    final cache = BuiltInMapCachingProvider.getOrCreateInstance(
      cacheDirectory: dir.path,
    );
    addTearDown(() async {
      await cache.destroy();
      await dir.delete(recursive: true);
    });
    await TileCacheService.initialize();
  });

  test('static mosaic fits the preview in physical pixels', () {
    final image = ParcelMapPreview.previewImage(
      FileImage(File('mosaic.png')),
      const Size(351, 200),
      2.5,
    );
    expect(image.width, 878);
    expect(image.height, 500);
    expect(image.policy, ResizeImagePolicy.fit);
  });

  test('world imagery covers zooms below the first base tile', () {
    const renderer = MapLayerRenderer(
      baseLayer: MapLayer.ttn,
      activeOverlays: {MapLayerType.sestoji},
      workerUrl: 'https://example.com',
    );
    final bases = renderer.buildBaseTileLayers();
    expect(bases.first.maxZoom, MapLayer.ttn.firstTileZoom);
    expect(bases.last.minZoom, MapLayer.ttn.firstTileZoom);
    expect(
      renderer.buildOverlayLayers().single.minZoom,
      MapLayer.proxyDefaultMinZoom,
    );
  });

  // Ljubljana is inside the Croatian box, which used to load a second,
  // empty orthophoto over it.
  final ljubljana = around(46.056, 14.506);
  final zagreb = around(45.81, 15.98);
  // Across the Kolpa at Metlika / Jurovski Brod.
  final border = around(45.63, 15.33, 0.05);

  test('the Slovenian orthophoto is alone inside Slovenia', () {
    expect(orthoPartnerInView(MapLayer.ortofoto, ljubljana, regions), isFalse);
    expect(orthoPartnerInView(MapLayer.ortofoto, border, regions), isTrue);
    expect(orthoPartnerInView(MapLayer.ortofoto, zagreb, regions), isTrue);
  });

  test('a fixed view keeps the partner only at the border', () {
    for (final bounds in [ljubljana, border]) {
      const base = MapLayer.ortofoto;
      final renderer = MapLayerRenderer(
        baseLayer: base,
        activeOverlays: const {},
        workerUrl: 'https://example.com',
        drawOrthoPartner: orthoPartnerInView(base, bounds, regions),
      );
      final layers = renderer.buildBaseTileLayers();
      // World imagery, the base, and at the border the partner.
      expect(layers, hasLength(bounds == border ? 3 : 2));
    }
  });

  test('the Croatian orthophoto is alone inside Croatia', () {
    expect(orthoPartnerInView(MapLayer.hrDof2023, zagreb, regions), isFalse);
    expect(orthoPartnerInView(MapLayer.hrDof2023, border, regions), isTrue);
  });

  test('a base without a partner never draws one', () {
    expect(
      orthoPartnerInView(MapLayer.openStreetMap, border, regions),
      isFalse,
    );
  });
}
