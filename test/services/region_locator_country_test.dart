import 'package:flutter_test/flutter_test.dart';
import 'package:gozdar/services/region_locator.dart';
import 'package:latlong2/latlong.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('regions tell Slovenia from Croatia', () async {
    await RegionLocator.instance.ensureLoaded();
    final loc = RegionLocator.instance;
    expect(
      loc.regionForPoint(const LatLng(46.0569, 14.5058))!.isSlovenian,
      isTrue,
    );
    // Gorski kotar, just across the border south of Kočevje.
    final hr = loc.regionForPoint(const LatLng(45.6409, 14.5762));
    expect(hr, isNotNull);
    expect(hr!.isSlovenian, isFalse);
  });
}
