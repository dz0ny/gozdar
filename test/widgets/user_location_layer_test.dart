import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gozdar/screens/map_tab.dart';
import 'package:gozdar/widgets/location_pointer.dart';
import 'package:gozdar/widgets/location_tracker.dart';
import 'package:gozdar/widgets/user_location_layer.dart';
import 'package:latlong2/latlong.dart';

/// Counts its own builds, standing in for the map tab around the layers.
class _CountingParent extends StatelessWidget {
  const _CountingParent({required this.builds, required this.children});

  final List<int> builds;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    builds[0]++;
    return MaterialApp(
      home: SizedBox(
        width: 400,
        height: 400,
        child: FlutterMap(
          options: const MapOptions(
            initialCenter: LatLng(46, 14),
            initialZoom: 15,
          ),
          children: children,
        ),
      ),
    );
  }
}

class _CountPaints extends CustomPainter {
  int paints = 0;

  @override
  void paint(Canvas canvas, Size size) => paints++;

  @override
  bool shouldRepaint(_CountPaints oldDelegate) => false;
}

void main() {
  testWidgets('a heading change repaints only the user marker', (tester) async {
    const center = LatLng(46, 14);
    final fix = ValueNotifier<UserFix?>(const UserFix(center, 0));
    addTearDown(fix.dispose);
    final vectors = _CountPaints();
    var taps = 0;
    await tester.pumpWidget(
      _CountingParent(
        builds: [0],
        children: [
          MapVectorLayers.group([
            CustomPaint(painter: vectors),
            MarkerLayer(
              markers: [
                Marker(
                  point: const LatLng(46, 14.005),
                  child: GestureDetector(
                    onTap: () => taps++,
                    child: const ColoredBox(
                      key: ValueKey('boundary point'),
                      color: Colors.green,
                    ),
                  ),
                ),
              ],
            ),
          ]),
          UserLocationLayer(fix: fix, size: 24, color: Colors.green),
          NavigationLineLayer(fix: fix, target: const LatLng(46.001, 14.001)),
        ],
      ),
    );
    await tester.pump();
    final initial = vectors.paints;
    expect(initial, greaterThan(0));
    final line = tester.widget<PolylineLayer>(find.byType(PolylineLayer));

    fix.value = const UserFix(center, 90);
    await tester.pump();
    expect(
      tester.widget<LocationPointer>(find.byType(LocationPointer)).heading,
      90,
    );
    expect(tester.widget(find.byType(PolylineLayer)), same(line));
    expect(vectors.paints, initial);

    fix.value = const UserFix(LatLng(46.0005, 14), 90);
    await tester.pump();
    expect(tester.widget(find.byType(PolylineLayer)), isNot(same(line)));
    expect(vectors.paints, initial);
    await tester.tap(find.byKey(const ValueKey('boundary point')));
    await tester.pump(const Duration(milliseconds: 350));
    expect(taps, 1);
  });

  testWidgets('draws nothing until the first fix, then follows each fix '
      'without rebuilding its parent', (tester) async {
    final fix = ValueNotifier<UserFix?>(null);
    addTearDown(fix.dispose);
    final builds = [0];

    await tester.pumpWidget(
      _CountingParent(
        builds: builds,
        children: [
          UserLocationLayer(fix: fix, size: 24, color: Colors.green),
          NavigationLineLayer(fix: fix, target: const LatLng(46.001, 14.001)),
        ],
      ),
    );
    expect(find.byType(LocationPointer), findsNothing);
    expect(find.byType(PolylineLayer), findsNothing);

    fix.value = const UserFix(LatLng(46, 14), 90);
    await tester.pump();

    final pointer = tester.widget<LocationPointer>(
      find.byType(LocationPointer),
    );
    expect(pointer.heading, 90);
    expect(pointer.size, 24);
    expect(find.byType(PolylineLayer), findsOneWidget);

    fix.value = const UserFix(LatLng(46.0005, 14), 180);
    await tester.pump();

    expect(
      tester.widget<LocationPointer>(find.byType(LocationPointer)).heading,
      180,
    );
    final marker = tester.widget<MarkerLayer>(find.byType(MarkerLayer));
    expect(marker.markers.single.point, const LatLng(46.0005, 14));
    expect(builds[0], 1);
  });
}
