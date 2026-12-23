import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gozdar/models/parcel.dart';
import 'package:gozdar/providers/map_provider.dart';
import 'package:gozdar/screens/map_tab.dart';
import 'package:gozdar/services/cadastral_service.dart';
import 'package:gozdar/services/map_parcels_worker.dart';
import 'package:gozdar/widgets/parcel_outline_layer.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

const _ring = [LatLng(46, 14), LatLng(46.001, 14), LatLng(46, 14.001)];

void main() {
  test('saved layers follow Freezed list identity and parcel edits', () {
    final layers = MapVectorLayers();
    final parcel = Parcel(name: 'A', polygon: _ring);
    final state = MapState(parcels: [parcel]);
    final saved = layers.saved(state.parcels)!;
    final next = state.copyWith(isLoadingLogs: true);
    expect(layers.saved(next.parcels), same(saved));

    parcel.polygon = _ring.reversed.toList();
    final edited = layers.saved(next.parcels)!;
    expect(edited, isNot(same(saved)));
    expect(edited.polygons.single.points, parcel.polygon);
    expect(layers.saved([parcel]), isNot(same(edited)));
    expect(layers.saved(const []), isNull);
  });

  test('auction refresh and removal invalidate only the auction layer', () {
    final layers = MapVectorLayers();
    final source = [
      const CadastralParcel(
        id: '1',
        cadastralMunicipality: 1,
        parcelNumber: '10',
        area: 100,
        polygon: _ring,
      ),
    ];
    layers.setVlake([Polyline(points: _ring)]);
    final vlake = layers.vlake!;
    final auctions = layers.auctions(source)!;
    expect(layers.auctions(source), same(auctions));
    expect(layers.auctions([...source]), isNot(same(auctions)));
    expect(layers.auctions(const []), isNull);
    expect(layers.vlake, same(vlake));
    layers.setVlake(const []);
    expect(layers.vlake, isNull);
  });

  testWidgets('vector rebuilds keep layers until colours or labels change', (
    tester,
  ) async {
    final layers = MapVectorLayers();
    layers.setOffline(
      [Polygon(points: _ring, color: Colors.green)],
      [Polygon(points: _ring, borderStrokeWidth: 2.5, label: '10')],
    );
    final fills = layers.fills!;
    final outlines = layers.outlines!;
    Widget map() => MaterialApp(
      home: FlutterMap(
        options: const MapOptions(
          initialCenter: LatLng(46, 14),
          initialZoom: 17,
        ),
        children: [
          MapVectorLayers.group([?layers.fills, ?layers.outlines]),
        ],
      ),
    );
    await tester.pumpWidget(map());
    await tester.pumpWidget(map());
    expect(tester.widget(find.byKey(fills.key!)), same(fills));
    expect(tester.widget(find.byKey(outlines.key!)), same(outlines));
    layers.setOffline(const [], [
      Polygon(points: _ring, borderColor: Colors.red, borderStrokeWidth: 2.5),
    ]);
    await tester.pumpWidget(map());
    expect(find.byKey(fills.key!), findsNothing);
    final updated = tester.widget<ParcelOutlineLayer>(
      find.byKey(outlines.key!),
    );
    expect(updated, isNot(same(outlines)));
    expect(updated.polygons.single.label, isNull);
    expect(updated.polygons.single.borderColor, Colors.red);
    layers.setOffline(const [], const []);
    await tester.pumpWidget(map());
    expect(find.byKey(outlines.key!), findsNothing);
  });

  final camera = MapCamera.initialCamera(const MapOptions());
  const end = MapEventSource.multiFingerEnd;
  const fling = MapEventSource.flingAnimationController;
  testWidgets('rotation, pan and fling settle only at the end of the fling', (
    tester,
  ) async {
    var count = 0;
    final settler = MapCameraSettler(() => count++);
    addTearDown(settler.dispose);
    settler.onEvent(MapEventRotateEnd(source: end, camera: camera));
    settler.onEvent(MapEventMoveEnd(source: end, camera: camera));
    await tester.pump(const Duration(milliseconds: 15));
    settler.onEvent(MapEventFlingAnimationStart(source: fling, camera: camera));
    await tester.pump(const Duration(milliseconds: 300));
    expect(count, 0);
    settler.onEvent(MapEventFlingAnimationEnd(source: fling, camera: camera));
    await tester.pump(const Duration(milliseconds: 300));
    expect(count, 1);
  });

  testWidgets('plain pan settles within 50 ms and disposal cancels a timer', (
    tester,
  ) async {
    var count = 0;
    final settler = MapCameraSettler(() => count++);
    final pan = MapEventMoveEnd(source: MapEventSource.dragEnd, camera: camera);
    settler.onEvent(pan);
    await tester.pump(const Duration(milliseconds: 50));
    expect(count, 1);
    settler.onEvent(pan);
    settler.dispose();
    await tester.pump(const Duration(milliseconds: 300));
    expect(count, 1);
  });

  testWidgets('a finger resting mid-drag settles once, moving on cancels it', (
    tester,
  ) async {
    var count = 0;
    final settler = MapCameraSettler(() => count++);
    addTearDown(settler.dispose);
    final move = MapEventMove(
      source: MapEventSource.onDrag,
      oldCamera: camera,
      camera: camera,
    );
    for (var i = 0; i < 5; i++) {
      settler.onEvent(move);
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(count, 0);
    await tester.pump(const Duration(milliseconds: 200));
    expect(count, 1);
  });

  testWidgets('controller moves settle at the last camera without MoveEnd', (
    tester,
  ) async {
    final controller = MapController();
    final settled = <MapCamera>[];
    final settler = MapCameraSettler(() => settled.add(controller.camera));
    addTearDown(controller.dispose);
    addTearDown(settler.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: FlutterMap(
          mapController: controller,
          options: MapOptions(onMapEvent: settler.onEvent),
          children: const [],
        ),
      ),
    );
    controller.move(_ring.first, 16);
    await tester.pump(const Duration(milliseconds: 100));
    controller.moveAndRotate(_ring.last, 17, 45);
    await tester.pump(const Duration(milliseconds: 160));
    expect(settled, isEmpty);
    await tester.pump(const Duration(milliseconds: 150));
    expect(settled.single.center, _ring.last);
    expect(settled.single.rotation, 45);
  });

  test('pending parcel queries match bounds, labels and categories', () async {
    final queries = PendingParcelQueries();
    final done = Completer<MapParcels>();
    var calls = 0;
    Future<MapParcels> load(bool labels, bool categories) =>
        queries.load(LatLngBounds.fromPoints(_ring), labels, categories, () {
          calls++;
          return done.future;
        });
    final requests = [
      load(true, true),
      load(false, true),
      load(true, false),
      load(true, true),
    ];
    expect(calls, 3);
    done.complete(const MapParcels([], {}));
    await Future.wait(requests);
    await load(true, true);
    expect(calls, 4);
  });
}
