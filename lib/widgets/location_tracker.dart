import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_compass/flutter_compass.dart';

import '../services/location_settings.dart';

/// Where the user is and which way they face.
@immutable
class UserFix {
  const UserFix(this.position, this.heading);

  final LatLng position;
  final double? heading;

  @override
  bool operator ==(Object other) =>
      other is UserFix &&
      other.position == position &&
      other.heading == heading;

  @override
  int get hashCode => Object.hash(position, heading);
}

/// Manages user location tracking and compass functionality
class LocationTracker {
  static const bool _isScreenshotRun = bool.fromEnvironment(
    'GOZDAR_SCREENSHOTS',
  );
  static const double _minGpsHeadingSpeedMps = 0.5;
  bool _disposed = false;
  bool _paused = false;
  bool _permissionGranted = false;
  Position? _userPosition;
  double? _compassHeading;
  double? _gpsHeading;
  StreamSubscription<Position>? _positionSubscription;
  StreamSubscription<CompassEvent>? _compassSubscription;

  @visibleForTesting
  bool get hasSubscriptions =>
      _positionSubscription != null || _compassSubscription != null;

  // Callbacks for state updates
  final Function(Position? position, double? heading)? onLocationUpdate;

  // Getters
  Position? get userPosition => _userPosition;
  double? get userHeading => _compassHeading ?? _gpsHeading;

  LocationTracker({this.onLocationUpdate});

  /// The latest fix, for widgets that redraw only the user's position, so a
  /// GPS fix or compass turn doesn't rebuild the whole map.
  final ValueNotifier<UserFix?> fix = ValueNotifier(null);

  void _updatePosition(Position position) {
    _userPosition = position;
    if (position.speed >= _minGpsHeadingSpeedMps &&
        position.heading >= 0 &&
        position.heading < 360) {
      _gpsHeading = position.heading;
    }
    _report();
  }

  void _report() {
    final position = _userPosition;
    if (position != null) {
      fix.value = UserFix(
        LatLng(position.latitude, position.longitude),
        userHeading,
      );
    }
    onLocationUpdate?.call(_userPosition, userHeading);
  }

  /// Smallest heading change, in degrees, worth redrawing the map for.
  static const double headingStepDeg = 2;

  /// Whether the heading went from [from] to [to] by at least
  /// [headingStepDeg], across north too (359° to 1° is 2°). A heading
  /// appearing or going away always counts.
  static bool headingMoved(double? from, double? to) {
    if (from == null || to == null) return from != to;
    final diff = (to - from).abs() % 360;
    return (diff > 180 ? 360 - diff : diff) >= headingStepDeg;
  }

  /// Initialize location tracking
  Future<void> initialize() async {
    if (_disposed || _isScreenshotRun) return;

    // Check location permission first
    LocationPermission permission = await Geolocator.checkPermission();
    if (_disposed) return;
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (_disposed) return;
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      debugPrint(
        'Location permission denied (permanently: ${permission == LocationPermission.deniedForever})',
      );
      return;
    }

    // Get initial position
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: GozdarLocationSettings.currentPosition,
      );
      if (_disposed) return;
      _updatePosition(position);
    } catch (e) {
      debugPrint('Error getting initial position: $e');
    }

    onPermissionResult(permission);
  }

  void onPermissionResult(LocationPermission permission) {
    _permissionGranted =
        permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
    if (!_paused) startTracking();
  }

  void pauseTracking() {
    _paused = true;
    _positionSubscription?.cancel();
    _positionSubscription = null;
    _compassSubscription?.cancel();
    _compassSubscription = null;
  }

  /// Resume only after the existing permission flow succeeds.
  void startTracking() {
    _paused = false;
    if (!_permissionGranted ||
        _disposed ||
        _isScreenshotRun ||
        _positionSubscription != null) {
      return;
    }
    // Start location updates
    _positionSubscription =
        Geolocator.getPositionStream(
          locationSettings: GozdarLocationSettings.stream,
        ).listen(
          _updatePosition,
          onError: (error) {
            debugPrint('Location stream error: $error');
          },
        );

    // Start compass updates
    if (_disposed) return;
    _compassSubscription = FlutterCompass.events?.listen(
      (CompassEvent event) {
        // The compass reports many times a second and jitters by fractions
        // of a degree; each report rebuilds the whole map tab. Only report
        // turns big enough to see on the heading marker.
        if (!headingMoved(_compassHeading, event.heading)) return;
        _compassHeading = event.heading;
        _report();
      },
      onError: (error) {
        _compassHeading = null;
        _report();
        debugPrint('Compass error: $error');
      },
    );
  }

  /// Dispose of resources
  void dispose() {
    _disposed = true;
    pauseTracking();
    fix.dispose();
  }
}
