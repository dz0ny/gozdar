import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gozdar/models/map_layer.dart';
import 'package:gozdar/services/region_locator.dart';
import 'package:gozdar/widgets/map_layer_renderer.dart';
import 'package:latlong2/latlong.dart';

LatLngBounds around(double lat, double lng, [double d = 0.02]) =>
    LatLngBounds(LatLng(lat - d, lng - d), LatLng(lat + d, lng + d));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final regions = RegionLocator.instance;
  setUpAll(regions.ensureLoaded);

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
