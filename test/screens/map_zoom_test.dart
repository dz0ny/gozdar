import 'package:flutter_test/flutter_test.dart';
import 'package:gozdar/screens/map_tab.dart';

void main() {
  test('zoom steps accumulate from the last applied zoom', () {
    expect(shouldApplyMapZoom(16, 16.24), isFalse);
    expect(shouldApplyMapZoom(16, 16.25), isTrue);
    expect(shouldApplyMapZoom(16, 15.75), isTrue);
  });

  test('marker, outline and label thresholds apply in both directions', () {
    for (final zoom in [15.0, 17.0]) {
      expect(shouldApplyMapZoom(zoom - 0.01, zoom), isTrue);
      expect(shouldApplyMapZoom(zoom, zoom - 0.01), isTrue);
      expect(shouldApplyMapZoom(zoom, zoom + 0.01), isFalse);
    }
  });
}
