import 'package:flutter_test/flutter_test.dart';
import 'package:gozdar/services/owner_lookup_service.dart';
import 'package:gozdar/services/si_valuation_service.dart';
import 'package:gozdar/widgets/map_long_press_menu.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../large_text.dart';

void main() {
  setUpAll(loadRoboto);

  Future<List<String>> open(
    WidgetTester tester, {
    required double scale,
    Size size = const Size(320, 640),
    String locale = 'sl',
    Future<OwnerInfo?>? owners,
    Future<ParcelValuation?>? value,
  }) async {
    final calls = <String>[];
    await pumpScaled(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => MapLongPressMenu.show(
              context,
              mapPosition: const LatLng(46, 14),
              parcelTitle: 'Parc. 1234/56',
              parcelKo: 'BABNA POLICA (1650)',
              parcelSubtitle: '12.345 m²',
              parcelOwner: 'Janez Novak Kovačič, Marija Novak Kovačič',
              parcelAddress: 'Babna Polica 12, 1386 Stari trg pri Ložu',
              parcelOwnerLookup: owners,
              parcelValuationLookup: value,
              parcelSecnjaCount: 12,
              onAddSecnja: () => calls.add('secnja'),
              onImportParcel: () => calls.add('import'),
              onNavigate: () => calls.add('navigate'),
              onRoad: () => calls.add('road'),
              onMeasureDistance: () {},
              onMeasureArea: () => calls.add('area'),
              mejnikiAvailable: true,
              showMejniki: false,
              onToggleMejniki: (_) {},
            ),
            child: const Text('open'),
          ),
        ),
      ),
      scale: scale,
      size: size,
      locale: locale,
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return calls;
  }

  for (final locale in ['sl', 'hr']) {
    for (final scale in [1.0, 1.3, 2.0, 3.1]) {
      testWidgets('every action can be reached, $locale at $scale', (
        tester,
      ) async {
        final calls = await open(tester, scale: scale, locale: locale);
        final import = find.text(locale == 'sl' ? 'Uvozi' : 'Uvezi');
        await tester.ensureVisible(import);
        await tester.pumpAndSettle();
        await tester.tap(import);
        await tester.pumpAndSettle();
        expect(calls, ['import']);
      });

      testWidgets('the measure group can be reached, $locale at $scale', (
        tester,
      ) async {
        final calls = await open(tester, scale: scale, locale: locale);
        final group = find.text(locale == 'sl' ? 'Merjenje' : 'Mjerenje');
        await tester.ensureVisible(group);
        await tester.pumpAndSettle();
        await tester.tap(group);
        await tester.pumpAndSettle();
        final area = find.text('Površina');
        await tester.ensureVisible(area);
        await tester.pumpAndSettle();
        await tester.tap(area);
        await tester.pumpAndSettle();
        expect(calls, ['area']);
      });
    }
  }

  testWidgets('large text lists the actions under the parcel title', (
    tester,
  ) async {
    await open(tester, scale: 2);
    final felling = tester.getRect(find.text('Sečnja'));
    final navigate = tester.getRect(find.text('Navigiraj'));
    expect(navigate.top, greaterThan(felling.bottom));
    expect(felling.left, navigate.left);
    expect(
      felling.top,
      lessThan(tester.getRect(find.text('BABNA POLICA (1650)')).top),
    );
    // The map stays visible above the sheet.
    expect(
      tester.getRect(find.byType(MapLongPressMenu)).top,
      greaterThan(640 * 0.25),
    );
  });

  testWidgets('normal text keeps the actions side by side', (tester) async {
    await open(tester, scale: 1, size: const Size(390, 844));
    final felling = tester.getRect(find.text('Sečnja'));
    expect(tester.getRect(find.text('Navigiraj')).top, felling.top);
    expect(
      felling.top,
      greaterThan(tester.getRect(find.text('BABNA POLICA (1650)')).bottom),
    );
  });

  testWidgets('loading lines wrap at large text', (tester) async {
    await open(
      tester,
      scale: 3.1,
      owners: Future.delayed(const Duration(seconds: 1), () => null),
      value: Future.delayed(const Duration(seconds: 1), () => null),
    );
    await tester.pump(const Duration(seconds: 2));
  });
}
