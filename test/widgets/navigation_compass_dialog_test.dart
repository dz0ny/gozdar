import 'package:flutter_test/flutter_test.dart';
import 'package:gozdar/widgets/navigation_compass_dialog.dart';

void main() {
  test('compass filters jitter but updates on accuracy or heading loss', () {
    final update = NavigationCompassDialog.shouldUpdateCompass;
    expect(update(359, 5, 0, 5), isFalse);
    expect(update(359, 5, 1, 5), isTrue);
    expect(update(359, 5, 0, 10), isTrue);
    expect(update(359, 5, null, 5), isTrue);
    expect(update(null, 5, 0, 5), isTrue);
  });
}
