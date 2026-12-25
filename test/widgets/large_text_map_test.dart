import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gozdar/models/map_layer.dart';
import 'package:gozdar/models/map_mode.dart';
import 'package:gozdar/models/parcel.dart';
import 'package:gozdar/screens/parcel_editor.dart';
import 'package:gozdar/widgets/attribution_chip.dart';
import 'package:gozdar/widgets/forest_summary_card.dart';
import 'package:gozdar/widgets/map_layer_selector.dart';
import 'package:gozdar/widgets/measurement_panel.dart';
import 'package:gozdar/widgets/numbered_dot.dart';
import 'package:gozdar/widgets/point_placing_panel.dart';
import 'package:gozdar/widgets/secnja_marking_panel.dart';
import 'package:gozdar/widgets/sheet_parts.dart';
import 'package:gozdar/widgets/wood_used_gauge.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import 'package:gozdar/services/tile_cache_service.dart';
import 'package:gozdar/providers/forest_provider.dart';
import 'package:gozdar/screens/forest_tab.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../large_text.dart';

/// Height of the tab bar under the map.
const _tabBar = 80.0;

final _shots = Platform.environment['SHOTS'];

Future<void> _shot(WidgetTester tester, String name) async {
  if (_shots == null) return;
  await tester.runAsync(() async {
    final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
    final image = await layer.toImage(Offset.zero & tester.view.physicalSize);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$_shots/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

Widget _onMap(Widget panel) => Scaffold(
  body: Padding(
    padding: const EdgeInsets.only(bottom: _tabBar),
    child: SizedBox.expand(
      child: Stack(
        children: [
          Positioned.fill(
            child: Align(alignment: Alignment.bottomCenter, child: panel),
          ),
        ],
      ),
    ),
  ),
);

/// With large text the panel ends below the crosshair and the way back is
/// seen at once. At the normal size everything is seen without scrolling.
void _expectPanelUsable(WidgetTester tester, double scale) {
  final panel = find.byType(CrosshairPanel);
  final map = tester.view.physicalSize.height - _tabBar;
  if (scale >= 1.3) {
    expect(tester.getTopLeft(panel).dy, greaterThanOrEqualTo(map / 2 + 22));
  } else {
    final scroll = tester.state<ScrollableState>(
      find.descendant(of: panel, matching: find.byType(Scrollable)).first,
    );
    expect(scroll.position.axis, Axis.vertical);
    expect(scroll.position.maxScrollExtent, 0);
  }
  final back = find.byIcon(Icons.arrow_back);
  expect(back.hitTestable(), findsOneWidget);
  expect(
    tester.getRect(back).bottom,
    lessThan(tester.getRect(find.byIcon(Icons.check).last).top),
  );
}

class _Forest extends ForestNotifier {
  @override
  Future<ForestData> build() async => ForestData(
    parcels: [
      for (var i = 1; i <= 2; i++)
        Parcel(
          id: i,
          name: 'Stari gozd $i',
          owner: 'Janez Novak',
          woodAllowance: 100,
          woodCut: 98.5,
          treesCut: 40,
        ),
    ],
    secnjaCounts: const {1: 12},
  );
}

void main() {
  setUpAll(() async {
    await loadRoboto();
    if (Platform.environment['ICONS'] case final icons?) {
      final bytes = File(icons).readAsBytesSync();
      final loader = FontLoader('MaterialIcons')
        ..addFont(Future.value(ByteData.sublistView(bytes)));
      await loader.load();
    }
    // No tiles are loaded: the test client answers 400 to everything.
    final dir = await Directory.systemTemp.createTemp('large-text-map-');
    final cache = BuiltInMapCachingProvider.getOrCreateInstance(
      cacheDirectory: dir.path,
    );
    addTearDown(() async {
      await cache.destroy();
      await dir.delete(recursive: true);
    });
    await TileCacheService.initialize();
  });

  for (final locale in ['sl', 'hr']) {
    for (final (scale, size) in [
      // An ordinary phone, then a small or zoomed one.
      (1.0, const Size(390, 844)),
      (1.0, const Size(360, 640)),
      (1.0, const Size(320, 640)),
      // Just under the size where layouts start to stack.
      (1.25, const Size(360, 740)),
      (1.3, const Size(320, 640)),
      (2.0, const Size(320, 640)),
      (3.1, const Size(320, 640)),
    ]) {
      group('$locale at $scale, ${size.width} wide', () {
        for (final isArea in [false, true]) {
          testWidgets('measuring (area: $isArea) panel is usable', (
            tester,
          ) async {
            final calls = <String>[];
            await pumpScaled(
              tester,
              _onMap(
                MeasurementPanel(
                  isArea: isArea,
                  hint: 'Premaknite zemljevid in dodajte naslednjo točko.',
                  value: isArea ? '12345 m²' : '12345 m',
                  units: isArea ? const ['m²', 'ha'] : const ['m', 'km'],
                  selectedUnit: 0,
                  onUnitSelected: (i) => calls.add('unit $i'),
                  onBack: () => calls.add('back'),
                  onUndo: () => calls.add('undo'),
                  onAddPoint: () => calls.add('add'),
                  onFinish: () => calls.add('finish'),
                ),
              ),
              scale: scale,
              size: size,
              locale: locale,
            );
            await _shot(
              tester,
              'measure-$isArea-$locale-$scale-${size.width.round()}',
            );
            _expectPanelUsable(tester, scale);
            expectNoCutText(tester, find.byType(CrosshairPanel));
            // The whole result, on one line, is above the buttons without scrolling.
            expect(
              tester.getBottomLeft(find.textContaining('12345 ')).dy,
              lessThan(tester.getTopLeft(find.byIcon(Icons.undo)).dy),
            );
            expect(
              tester.getSize(find.textContaining('12345 ')).height,
              inInclusiveRange(28, 100),
            );
            // All three without scrolling.
            await tester.tap(find.byIcon(Icons.arrow_back));
            await tester.tap(find.byIcon(Icons.undo));
            await tester.tap(find.byIcon(Icons.add_location_alt));
            await tester.tap(find.byIcon(Icons.check));
            await tester.ensureVisible(find.text(isArea ? 'ha' : 'km'));
            await tester.pump();
            await tester.tap(find.text(isArea ? 'ha' : 'km'));
            expect(calls, ['back', 'undo', 'add', 'finish', 'unit 1']);
          });
        }

        testWidgets('tree marking panel is usable', (tester) async {
          final calls = <String>[];
          await pumpScaled(
            tester,
            _onMap(
              SecnjaMarkingPanel(
                title: '🪓 Sečnja · 1234/5',
                place: 'STARI TRG (1650)',
                count: 4,
                species: const ['Smreka', 'Bukev', 'Jelka'],
                selectedSpecies: 'Bukev',
                onSpeciesSelected: (s) => calls.add('$s'),
                onAddSpecies: () {},
                onUndo: () => calls.add('undo'),
                onMark: () => calls.add('mark'),
                onLocate: () => calls.add('locate'),
                onFinish: () => calls.add('finish'),
                onShare: () => calls.add('share'),
              ),
            ),
            scale: scale,
            size: size,
            locale: locale,
          );
          await _shot(tester, 'secnja-$locale-$scale-${size.width.round()}');
          _expectPanelUsable(tester, scale);
          expectNoCutText(tester, find.byType(CrosshairPanel));
          await tester.tap(find.byIcon(Icons.undo));
          await tester.tap(find.byIcon(Icons.carpenter).last);
          await tester.tap(find.byIcon(Icons.my_location));
          await tester.tap(find.byIcon(Icons.check).last);
          await tester.ensureVisible(find.text('Smreka'));
          await tester.pump();
          await tester.tap(find.text('Smreka'));
          await tester.ensureVisible(find.byIcon(Icons.ios_share));
          await tester.pump();
          await tester.tap(find.byIcon(Icons.ios_share));
          expect(calls, [
            'undo',
            'mark',
            'locate',
            'finish',
            'Smreka',
            'share',
          ]);
        });

        testWidgets('placing a point panel is usable', (tester) async {
          final saved = <String>[];
          await pumpScaled(
            tester,
            _onMap(
              PointPlacingPanel(
                defaultName: 'Točka 6',
                onSave: saved.add,
                onLocate: () {},
                onCancel: () {},
              ),
            ),
            scale: scale,
            size: size,
            locale: locale,
          );
          await _shot(tester, 'point-$locale-$scale-${size.width.round()}');
          _expectPanelUsable(tester, scale);
          await tester.tap(find.byIcon(Icons.check));
          expect(saved, ['Točka 6']);
        });

        testWidgets('forest summary and gauge show whole numbers', (
          tester,
        ) async {
          await pumpScaled(
            tester,
            const Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ForestSummaryCard(
                      area: '123,45 ha',
                      parcels: '128',
                      trees: '1234',
                      cut: '1.234,5 m³',
                    ),
                    WoodUsedGauge(percent: 100),
                  ],
                ),
              ),
            ),
            scale: scale,
            size: size,
            locale: locale,
          );
          await _shot(tester, 'summary-$locale-$scale-${size.width.round()}');
          expectNoCutText(tester, find.byType(Scaffold));
          expect(
            tester.getSize(find.text('100 %')).height,
            lessThan(12 * scale * 2),
          );
        });

        testWidgets('forest tab: cards show their numbers and buttons', (
          tester,
        ) async {
          await pumpScaled(
            tester,
            ProviderScope(
              overrides: [forestNotifierProvider.overrideWith(_Forest.new)],
              child: const ForestTab(),
            ),
            scale: scale,
            size: size,
            locale: locale,
          );
          await tester.pump(const Duration(milliseconds: 100));
          await _shot(tester, 'forest-$locale-$scale-${size.width.round()}');
          await tester.scrollUntilVisible(
            find.byIcon(Icons.ios_share),
            200,
            scrollable: find
                .descendant(
                  of: find.byType(ListView),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
          await tester.pump();
          await _shot(tester, 'forest2-$locale-$scale-${size.width.round()}');
          expect(find.byType(WoodUsedGauge), findsWidgets);
          expectNoCutText(tester, find.byType(ListView));
        });

        testWidgets('layer picker shows whole labels', (tester) async {
          await pumpScaled(
            tester,
            Scaffold(
              body: MapLayerSelector(
                currentBaseLayer: MapLayer.ortofoto,
                activeOverlays: const {},
                workerUrl: null,
                onBaseLayerChanged: (_) {},
                onOverlayToggled: (_) {},
                mode: MapMode.values.first,
                onModeChanged: (m) => m.defaultsFor(croatian: false),
                onResetMode: () =>
                    MapMode.values.first.defaultsFor(croatian: false),
                onImportFile: () {},
                onDownloadTiles: () {},
              ),
            ),
            scale: scale,
            size: size,
            locale: locale,
          );
          for (final (i, icon) in [
            Icons.explore_outlined,
            Icons.layers,
            Icons.tune,
          ].indexed) {
            final tab = find.descendant(
              of: find.byType(TabBar),
              matching: find.byIcon(icon),
            );
            await tester.ensureVisible(tab);
            await tester.pump(const Duration(milliseconds: 400));
            await tester.tap(tab);
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 400));
            await tester.pump(const Duration(milliseconds: 400));
            await _shot(
              tester,
              'layers$i-$locale-$scale-${size.width.round()}',
            );
            expectNoCutText(tester, find.byType(MapLayerSelector));
          }
          // Each tab is tall enough for its icon and label.
          for (final tab in find.byType(Tab).evaluate()) {
            final box = tester.getRect(find.byWidget(tab.widget));
            final label = tester.getRect(
              find.descendant(
                of: find.byWidget(tab.widget),
                matching: find.text((tab.widget as Tab).text!),
              ),
            );
            expect(label.bottom, lessThanOrEqualTo(box.bottom + 0.5));
          }
        });

        testWidgets('parcel editor leaves room for the map', (tester) async {
          await pumpScaled(
            tester,
            ParcelEditor(
              parcel: Parcel(
                name: 'Stari gozd',
                polygon: const [
                  LatLng(46.05, 14.50),
                  LatLng(46.05, 14.51),
                  LatLng(46.06, 14.51),
                ],
              ),
            ),
            scale: scale,
            size: size,
            locale: locale,
          );
          expectNoCutText(
            tester,
            find.ancestor(
              of: find.byIcon(Icons.undo),
              matching: find.byType(Card),
            ),
          );
          await _shot(tester, 'editor-$locale-$scale-${size.width.round()}');
          expect(
            tester.getSize(find.byType(FlutterMap)).height,
            greaterThan(220),
          );
          // Labels are never shrunk to fit.
          expect(
            find.ancestor(
              of: find.text('Uredi'),
              matching: find.byType(FittedBox),
            ),
            findsNothing,
          );
          // The buttons over the map don't cover each other.
          expect(find.byIcon(Icons.fit_screen).hitTestable(), findsOneWidget);
          await tester.tap(find.byIcon(Icons.undo));
          await tester.pump();
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 5));
        });
      });
    }
  }

  testWidgets('numbers stay inside their dot', (tester) async {
    for (final scale in [1.0, 2.0, 3.1]) {
      for (final number in [1, 88, 188]) {
        await pumpScaled(
          tester,
          Center(
            child: NumberedDot(
              number: number,
              color: Colors.teal,
              size: 22,
              fontSize: 11,
            ),
          ),
          scale: scale,
        );
        final dot = tester.getRect(find.byType(NumberedDot));
        final text = tester.getRect(find.text('$number'));
        expect(dot.contains(text.topLeft), isTrue);
        expect(dot.contains(text.bottomRight), isTrue);
        expect(dot.width, lessThanOrEqualTo(48));
      }
    }
  });

  testWidgets('map sources stay on one line and open the rights', (
    tester,
  ) async {
    var taps = 0;
    await pumpScaled(
      tester,
      Align(
        alignment: Alignment.bottomLeft,
        child: AttributionChip(
          text: 'GURS | Zavod za gozdove Slovenije | © OpenStreetMap',
          onTap: () => taps++,
        ),
      ),
      scale: 3.1,
    );
    final box = tester.getRect(find.byType(AttributionChip));
    expect(box.right, lessThanOrEqualTo(320));
    await tester.tap(find.byType(AttributionChip));
    expect(taps, 1);
  });
}
