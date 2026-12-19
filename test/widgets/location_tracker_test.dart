import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:gozdar/widgets/location_tracker.dart';

void main() {
  test('resume waits for permission and a late grant respects pause', () {
    final tracker = LocationTracker();
    addTearDown(tracker.dispose);
    tracker.startTracking();
    expect(tracker.hasSubscriptions, isFalse);
    tracker.onPermissionResult(LocationPermission.denied);
    tracker.pauseTracking();
    tracker.startTracking();
    expect(tracker.hasSubscriptions, isFalse);
    tracker.pauseTracking();
    tracker.onPermissionResult(LocationPermission.whileInUse);
    expect(tracker.hasSubscriptions, isFalse);
  });
}
