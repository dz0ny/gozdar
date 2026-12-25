import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:latlong2/latlong.dart';

import '../l10n/l10n.dart';
import '../utils/text_fit.dart';
import '../services/location_settings.dart';
import '../utils/formats.dart';
import 'compass_painter.dart';
import 'location_tracker.dart';

/// Compass-only navigation dialog (no map)
/// Shows compass with bearing/distance info to target location
class NavigationCompassDialog extends StatefulWidget {
  static bool shouldUpdateCompass(
    double? heading,
    double? accuracy,
    double? nextHeading,
    double? nextAccuracy,
  ) =>
      accuracy != nextAccuracy ||
      LocationTracker.headingMoved(heading, nextHeading);

  final LatLng targetLocation;
  final String targetName;

  /// Clears the target, and with it the line to it on the map. When set,
  /// the dialog shows an "end navigation" button that calls it and closes.
  final VoidCallback? onEndNavigation;

  const NavigationCompassDialog({
    super.key,
    required this.targetLocation,
    required this.targetName,
    this.onEndNavigation,
  });

  @override
  State<NavigationCompassDialog> createState() =>
      _NavigationCompassDialogState();
}

class _NavigationCompassDialogState extends State<NavigationCompassDialog> {
  double? _currentHeading;
  double? _compassAccuracy;
  Position? _currentPosition;
  StreamSubscription<CompassEvent>? _compassSubscription;
  StreamSubscription<Position>? _positionSubscription;
  bool _showDMS = false;
  bool _locationDenied = false;

  /// When the last GPS fix arrived, and whether the stream reported an error
  /// since. Either makes the readings stale, which the UI must show.
  DateTime? _lastFixAt;
  bool _gpsError = false;

  /// Ticks once a second so the age of the last fix stays current.
  Timer? _ageTimer;

  /// A fix older than this counts as a lost signal.
  static const _staleAfter = Duration(seconds: 15);

  @override
  void initState() {
    super.initState();
    _initializeStreams();
    _ageTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _lastFixAt != null) setState(() {});
    });
  }

  void _onFix(Position position) {
    if (!mounted) return;
    setState(() {
      _currentPosition = position;
      _lastFixAt = DateTime.now();
      _gpsError = false;
    });
  }

  /// No GPS signal: the stream errored or the last fix is too old.
  bool get _gpsLost {
    if (_locationDenied) return false;
    if (_gpsError) return true;
    final at = _lastFixAt;
    return at != null && DateTime.now().difference(at) > _staleAfter;
  }

  Future<bool> _ensureLocationPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    final granted =
        permission != LocationPermission.denied &&
        permission != LocationPermission.deniedForever;
    if (mounted) {
      setState(() => _locationDenied = !granted);
    }
    return granted;
  }

  Future<void> _initializeStreams() async {
    // Subscribe to compass updates
    final compassStream = FlutterCompass.events;
    if (compassStream != null) {
      _compassSubscription = compassStream.listen(
        (event) {
          if (mounted &&
              NavigationCompassDialog.shouldUpdateCompass(
                _currentHeading,
                _compassAccuracy,
                event.heading,
                event.accuracy,
              )) {
            setState(() {
              _currentHeading = event.heading;
              _compassAccuracy = event.accuracy;
            });
          }
        },
        onError: (Object error) {
          if (mounted) {
            setState(() {
              _currentHeading = null;
              _compassAccuracy = null;
            });
          }
        },
      );
    }

    // Ensure location permission before using position APIs
    final granted = await _ensureLocationPermission();
    if (!granted || !mounted) {
      return;
    }

    // Subscribe to position updates
    _positionSubscription =
        Geolocator.getPositionStream(
          locationSettings: GozdarLocationSettings.stream,
        ).listen(
          _onFix,
          onError: (error) {
            debugPrint('Position stream error: $error');
            if (mounted) setState(() => _gpsError = true);
          },
        );

    // Get initial position
    _getCurrentPosition();
  }

  Future<void> _getCurrentPosition() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: GozdarLocationSettings.currentPosition,
      );
      _onFix(position);
    } catch (e) {
      debugPrint('Error getting current position: $e');
      if (mounted && _lastFixAt == null) setState(() => _gpsError = true);
    }
  }

  @override
  void dispose() {
    _ageTimer?.cancel();
    _compassSubscription?.cancel();
    _positionSubscription?.cancel();
    super.dispose();
  }

  // Get current heading (prefer compass over GPS)
  double? get currentHeading {
    if (_currentHeading != null) return _currentHeading;
    if (_currentPosition?.heading != null && _currentPosition!.heading >= 0) {
      return _currentPosition!.heading;
    }
    return null;
  }

  double? _calculateBearing() {
    if (_currentPosition == null) return null;

    final dLon =
        (widget.targetLocation.longitude - _currentPosition!.longitude) *
        pi /
        180;
    final lat1Rad = _currentPosition!.latitude * pi / 180;
    final lat2Rad = widget.targetLocation.latitude * pi / 180;

    final y = sin(dLon) * cos(lat2Rad);
    final x =
        cos(lat1Rad) * sin(lat2Rad) - sin(lat1Rad) * cos(lat2Rad) * cos(dLon);

    final bearing = atan2(y, x) * 180 / pi;
    return (bearing + 360) % 360;
  }

  double? _calculateDistance() {
    if (_currentPosition == null) return null;

    const R = 6371000; // Earth's radius in meters
    final dLat =
        (widget.targetLocation.latitude - _currentPosition!.latitude) *
        pi /
        180;
    final dLon =
        (widget.targetLocation.longitude - _currentPosition!.longitude) *
        pi /
        180;

    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_currentPosition!.latitude * pi / 180) *
            cos(widget.targetLocation.latitude * pi / 180) *
            sin(dLon / 2) *
            sin(dLon / 2);

    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  String _bearingToCardinal(double bearing) {
    final l = L10n.current;
    final directions = [
      l.mapwCompassN,
      l.mapwCompassNE,
      l.mapwCompassE,
      l.mapwCompassSE,
      l.mapwCompassS,
      l.mapwCompassSW,
      l.mapwCompassW,
      l.mapwCompassNW,
    ];
    final index = ((bearing + 22.5) / 45).floor() % 8;
    return directions[index];
  }

  String _formatDistance(double meters) => Fmt.distance(meters);

  String _formatDMS(double degrees, bool isLatitude) {
    final direction = isLatitude
        ? (degrees >= 0 ? 'N' : 'S')
        : (degrees >= 0 ? 'E' : 'W');

    final absolute = degrees.abs();
    final deg = absolute.floor();
    final minDecimal = (absolute - deg) * 60;
    final min = minDecimal.floor();
    final sec = (minDecimal - min) * 60;

    return '$deg°${min.toString().padLeft(2, '0')}\'${sec.toStringAsFixed(1).padLeft(4, '0')}"$direction';
  }

  // Check if compass accuracy is low
  String? get _accuracyWarning {
    if (_compassAccuracy != null && _compassAccuracy! > 30) {
      return L10n.current.mapwCompassLowAccuracy(_compassAccuracy!.round());
    } else if (_compassAccuracy != null && _compassAccuracy! > 15) {
      return L10n.current.mapwCompassMediumAccuracy(_compassAccuracy!.round());
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final heading = currentHeading;
    final bearing = _calculateBearing();
    final distance = _calculateDistance();
    final accuracyWarning = _accuracyWarning;

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          _buildHeader(context),

          Flexible(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Location permission denied
                  if (_locationDenied)
                    Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.location_off,
                            color: Colors.orange.shade700,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              context.l10n.mapwLocationPermissionDenied,
                              style: TextStyle(
                                color: Colors.orange.shade700,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Lost GPS signal: the readings below are from the last fix.
                  if (_gpsLost) _buildGpsLostBanner(context),

                  // Accuracy warning
                  if (accuracyWarning != null)
                    Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _compassAccuracy! > 30
                            ? Colors.red.shade100
                            : Colors.orange.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _compassAccuracy! > 30
                                ? Icons.error_outline
                                : Icons.warning_amber_outlined,
                            color: _compassAccuracy! > 30
                                ? Colors.red.shade700
                                : Colors.orange.shade700,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              accuracyWarning,
                              style: TextStyle(
                                color: _compassAccuracy! > 30
                                    ? Colors.red.shade700
                                    : Colors.orange.shade700,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Compass + Info
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        // Info row: Distance, Bearing, Direction
                        _buildInfoRow(bearing, distance),
                        const SizedBox(height: 24),

                        // Compass
                        // Smaller when the screen is, so the readings stay near it.
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 280),
                          child: AspectRatio(
                            aspectRatio: 1,
                            child: CustomPaint(
                              painter: CompassPainter(
                                heading: heading ?? 0,
                                hasHeading: heading != null,
                                currentPosition: _currentPosition,
                                targetLocation: widget.targetLocation,
                                theme: Theme.of(context),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Target coordinates
                        _buildCoordinatesCard(),
                        if (widget.onEndNavigation != null) ...[
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () {
                                widget.onEndNavigation!();
                                Navigator.pop(context);
                              },
                              icon: const Icon(Icons.wrong_location_outlined),
                              label: Text(context.l10n.mapwEndNavigation),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGpsLostBanner(BuildContext context) {
    final at = _lastFixAt;
    final l10n = context.l10n;
    final detail = at == null
        ? l10n.mapwGpsNoFixYet
        : l10n.mapwGpsLastFixAge(DateTime.now().difference(at).inSeconds);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.gps_off, color: Colors.orange.shade700, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '${l10n.mapwGpsLost} · $detail',
              style: TextStyle(
                color: Colors.orange.shade700,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  context.l10n.mapwCompass,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  widget.targetName,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                  overflow: needsRoomyLayout(context)
                      ? null
                      : TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 48), // Balance the close button
        ],
      ),
    );
  }

  Widget _buildInfoRow(double? bearing, double? distance) {
    final gpsAccuracy = _currentPosition?.accuracy;
    final cards = [
      _buildInfoCard(
        context.l10n.mapwDistance,
        distance != null ? _formatDistance(distance) : '--',
        Icons.straighten,
      ),
      _buildInfoCard(
        context.l10n.mapwAzimuth,
        bearing != null ? '${bearing.round()}°' : '--',
        Icons.navigation,
      ),
      _buildInfoCard(
        context.l10n.mapwDirection,
        bearing != null ? _bearingToCardinal(bearing) : '--',
        Icons.explore,
      ),
      _buildInfoCard(
        'GPS',
        gpsAccuracy != null ? '±${gpsAccuracy.round()}m' : '--',
        Icons.gps_fixed,
        color: _gpsLost
            ? Theme.of(context).colorScheme.onSurfaceVariant
            : gpsAccuracy != null
            ? (gpsAccuracy <= 5
                  ? Colors.green
                  : gpsAccuracy <= 15
                  ? Colors.orange
                  : Colors.red)
            : null,
      ),
    ];
    if (!needsRoomyLayout(context)) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: cards,
      );
    }
    // Two by two, so large readings stay whole.
    Widget pair(int i) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: cards[i]),
        const SizedBox(width: 8),
        Expanded(child: cards[i + 1]),
      ],
    );
    return Column(children: [pair(0), const SizedBox(height: 12), pair(2)]);
  }

  Widget _buildInfoCard(
    String label,
    String value,
    IconData icon, {
    Color? color,
  }) {
    final displayColor = color ?? Theme.of(context).colorScheme.primary;
    return Column(
      children: [
        Icon(icon, size: 24, color: displayColor),
        const SizedBox(height: 4),
        Text(
          value,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.bold, color: displayColor),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildCoordinatesCard() {
    final String displayText;
    if (_showDMS) {
      displayText =
          '${_formatDMS(widget.targetLocation.latitude, true)} ${_formatDMS(widget.targetLocation.longitude, false)}';
    } else {
      displayText =
          '${widget.targetLocation.latitude.toStringAsFixed(5)}, ${widget.targetLocation.longitude.toStringAsFixed(5)}';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.location_on, color: Colors.red, size: 20),
            const SizedBox(width: 8),
            Flexible(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _showDMS = !_showDMS;
                  });
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        displayText,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.swap_horiz,
                      size: 16,
                      color: Colors.grey.shade400,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 4),
            IconButton(
              icon: const Icon(Icons.copy, size: 18),
              tooltip: context.l10n.mapwCopyCoordinates,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              onPressed: () {
                final copyText =
                    '${widget.targetLocation.latitude.toStringAsFixed(6)}, ${widget.targetLocation.longitude.toStringAsFixed(6)}';
                Clipboard.setData(ClipboardData(text: copyText));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(context.l10n.mapwCoordinatesCopied),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
