import 'package:flutter_test/flutter_test.dart';
import 'package:gozdar/models/map_layer.dart';
import 'package:gozdar/services/map_preferences_service.dart';
import 'package:gozdar/services/state_border_service.dart';
import 'package:latlong2/latlong.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the bundled border is one detailed line without the coast', () async {
    final pieces = await StateBorderService.instance.load();
    expect(pieces, isNotEmpty);
    for (var i = 1; i < pieces.length; i++) {
      expect(pieces[i].first, pieces[i - 1].last);
    }

    const distance = Distance();
    final points = [for (final p in pieces) ...p];
    double nearest(LatLng to) =>
        points.map((p) => distance(p, to)).reduce((a, b) => a < b ? a : b);

    expect(points.length, greaterThan(50000));
    // Triglav's neighbour Mangart lies on the border, Piran on the coast.
    expect(nearest(const LatLng(46.4397, 13.6543)), lessThan(200));
    expect(nearest(const LatLng(45.5285, 13.5681)), greaterThan(3000));
    // The ends: the Dragonja mouth and Lazaret, either way round.
    expect(distance(points.first, points.last), greaterThan(10000));
  });

  test('the border layer never asks for tiles', () {
    expect(
      MapLayer.drzavnaMeja.resolveUrlTemplate(
        MapPreferencesService.defaultWorkerUrl,
      ),
      isNull,
    );
  });
}
