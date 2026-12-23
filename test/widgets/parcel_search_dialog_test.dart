import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gozdar/l10n/l10n.dart';
import 'package:gozdar/services/address_lookup_service.dart';
import 'package:gozdar/services/cadastral_service.dart';
import 'package:gozdar/services/ko_locator.dart';
import 'package:gozdar/services/owner_lookup_service.dart';
import 'package:gozdar/services/place_search_service.dart';
import 'package:gozdar/theme/app_theme.dart';
import 'package:gozdar/widgets/parcel_search_dialog.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:sqlite3/sqlite3.dart';

import '../fixtures/address_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  KoLocator.instance.loadForTesting(
    File('test/fixtures/ko_index_small.json').readAsStringSync(),
  );

  // Inside BABNO POLJE of the fixture index.
  const babnoCenter = LatLng(45.655, 14.555);

  Future<void> open(
    WidgetTester tester, {
    LatLng? center = babnoCenter,
    void Function(AddressHit)? onAddressFound,
    Future<bool> Function(WfsParcel)? onQuickAdd,
    void Function(LatLng)? onPointFound,
  }) async {
    ParcelSearchDialog.forgetLastSearch();
    tester.view.physicalSize = const Size(1080, 2200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('sl'),
        theme: AppTheme.greenTheme,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => ParcelSearchDialog.show(
                context: context,
                mapController: MapController(),
                center: center,
                onParcelFound: (_) {},
                onAddressFound: onAddressFound,
                onQuickAdd: onQuickAdd,
                onPointFound: onPointFound,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pumpAndSettle();
  }

  testWidgets('typed coordinates are the only row and open the point', (
    tester,
  ) async {
    LatLng? found;
    await open(tester, onPointFound: (p) => found = p);
    await type(tester, '45.655, 14.555');

    expect(find.byType(ListTile), findsOneWidget);
    expect(find.text('45.655000, 14.555000'), findsOneWidget);
    expect(
      find.widgetWithText(ListTile, 'KO BABNO POLJE (1651)'),
      findsOneWidget,
    );
    await tester.tap(find.byType(ListTile));
    await tester.pumpAndSettle();
    expect(found, const LatLng(45.655, 14.555));
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('OpenStreetMap is asked only on a tap, and the place opens', (
    tester,
  ) async {
    var requests = 0;
    var status = 500;
    final original = PlaceSearchService.instance;
    addTearDown(() => PlaceSearchService.instance = original);
    PlaceSearchService.instance = PlaceSearchService(
      client: MockClient((_) async {
        requests++;
        return http.Response(
          '[{"lat":"45.62925","lon":"14.36722","name":"Masun",'
          '"display_name":"Masun, Ilirska Bistrica"}]',
          status,
        );
      }),
      endpoint: () async => null,
      minInterval: Duration.zero,
    );
    LatLng? found;
    await open(tester, onPointFound: (p) => found = p);
    await tester.enterText(find.byType(TextField), 'Masun');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.runAsync(() => Future.delayed(const Duration(seconds: 1)));
    await tester.pumpAndSettle();
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(requests, 0);

    final ask = find.text('Išči »Masun« v OpenStreetMap');
    await tester.tap(ask);
    await tester.pumpAndSettle();
    expect(requests, 1);
    expect(find.textContaining('ne odgovarja'), findsOneWidget);

    status = 200;
    await tester.tap(ask);
    await tester.pumpAndSettle();
    expect(ask, findsNothing);
    expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
    await tester.tap(find.textContaining('45.62925, 14.36722'));
    await tester.pumpAndSettle();
    expect(found, const LatLng(45.62925, 14.36722));
  });

  testWidgets('opens with the KO under the map centre preselected', (
    tester,
  ) async {
    await open(tester);

    expect(find.text('Iskanje parcele'), findsOneWidget);
    expect(
      find.widgetWithText(InputChip, 'KO BABNO POLJE (1651)'),
      findsOneWidget,
    );
    // Empty state before anything is typed.
    expect(find.textContaining('Vnesite številko parcele'), findsOneWidget);
    // The field takes focus straight away.
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.autofocus, isTrue);
  });

  testWidgets('no chip value when the map is outside any KO', (tester) async {
    await open(tester, center: const LatLng(48.0, 16.0));
    expect(find.byType(InputChip), findsNothing);
    expect(find.text('Vse katastrske občine'), findsOneWidget);
  });

  testWidgets('a parcel number is suggested in the preselected KO', (
    tester,
  ) async {
    await open(tester);
    await type(tester, '123/4');

    expect(find.text('Parcela 123/4'), findsOneWidget);
    expect(find.text('KO BABNO POLJE (1651)'), findsNWidgets(2)); // chip + row
  });

  testWidgets('parcel rows get a quick add button before the target', (
    tester,
  ) async {
    await open(tester, onQuickAdd: (_) async => true);
    await type(tester, '123/4');
    expect(find.byTooltip('Dodaj med moje parcele'), findsOneWidget);
    expect(find.byIcon(Icons.my_location), findsWidgets);
  });

  testWidgets('no quick add without a handler', (tester) async {
    await open(tester);
    await type(tester, '123/4');
    expect(find.byTooltip('Dodaj med moje parcele'), findsNothing);
  });

  testWidgets('KO names autocomplete ignoring case and diacritics, and the '
      'tapped KO replaces the chip', (tester) async {
    await open(tester);
    await type(tester, 'sentjur');

    expect(find.text('ŠENTJUR'), findsOneWidget);
    expect(find.text('Katastrska občina 2001'), findsOneWidget);

    await tester.tap(find.text('ŠENTJUR'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(InputChip, 'KO ŠENTJUR (2001)'), findsOneWidget);
    expect(find.text('KO BABNO POLJE (1651)'), findsNothing);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );
  });

  testWidgets('removing the chip searches every KO; "<KO> <number>" works', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.byTooltip('Odstrani katastrsko občino'));
    await tester.pumpAndSettle();
    expect(find.byType(InputChip), findsNothing);

    await type(tester, 'trg 88');
    expect(find.text('Parcela 88'), findsOneWidget);
    expect(find.text('KO STARI TRG (2002)'), findsOneWidget);
  });

  testWidgets('a number without any KO asks for one', (tester) async {
    await open(tester, center: null);
    await type(tester, '55/1');
    expect(find.textContaining('izberite katastrsko občino'), findsWidgets);
  });

  testWidgets('reopening restores the last query and its suggestions', (
    tester,
  ) async {
    await open(tester);
    await type(tester, '123/4');
    expect(find.text('Parcela 123/4'), findsOneWidget);

    await tester.tap(find.byTooltip('Prekliči'));
    await tester.pumpAndSettle();
    expect(find.text('Parcela 123/4'), findsNothing);

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '123/4',
    );
    expect(find.text('Parcela 123/4'), findsOneWidget);
    expect(
      find.widgetWithText(InputChip, 'KO BABNO POLJE (1651)'),
      findsOneWidget,
    );
  });

  testWidgets('no matches shows the empty state', (tester) async {
    await open(tester, center: null);
    await type(tester, 'zzzzzz');
    expect(find.text('Ni zadetkov.'), findsOneWidget);
  });

  testWidgets('owner names are suggested with their KO on a second line', (
    tester,
  ) async {
    final dir = Directory.systemTemp.createTempSync('owners-');
    addTearDown(() => dir.deleteSync(recursive: true));
    final path = '${dir.path}/owners.sqlite';
    sqlite3.open(path)
      ..execute(
        'CREATE TABLE owners(sifko INT, parcela TEXT, lastnik TEXT, '
        'naslov TEXT, imeko TEXT, obcina TEXT)',
      )
      ..execute(
        "INSERT INTO owners VALUES "
        "(1651,'1234/2','NOVAK JANEZ','BABNO POLJE 12','BABNO POLJE',NULL),"
        "(1700,'5','NOVAK ANA',NULL,'KOZARIŠČE',NULL)",
      )
      ..close();
    OwnerLookupService.instance.openForTesting(path);

    await open(tester);
    await tester.enterText(find.byType(TextField), 'novak');
    await tester.pump(const Duration(milliseconds: 400));
    // The search runs on a real background isolate.
    await tester.runAsync(() => Future.delayed(const Duration(seconds: 1)));
    await tester.pumpAndSettle();

    // Only the owner in the preselected KO.
    expect(find.text('Parcela 1234/2'), findsOneWidget);
    expect(
      find.text('KO BABNO POLJE • NOVAK JANEZ • BABNO POLJE 12'),
      findsOneWidget,
    );
    expect(find.text('Parcela 5'), findsNothing);

    // Dropping the KO filter shows both.
    await tester.tap(find.byTooltip('Odstrani katastrsko občino'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.runAsync(() => Future.delayed(const Duration(seconds: 1)));
    await tester.pumpAndSettle();
    expect(find.text('Parcela 5'), findsOneWidget);
    expect(find.text('KO KOZARIŠČE • NOVAK ANA'), findsOneWidget);
  });

  testWidgets('house numbers are suggested and tapped', (tester) async {
    final dir = Directory.systemTemp.createTempSync('addresses-');
    addTearDown(() => dir.deleteSync(recursive: true));
    openAddressFixture(dir);
    // Registered last, so it runs first: close before the file goes.
    addTearDown(AddressLookupService.instance.closeForTesting);

    AddressHit? found;
    await open(tester, onAddressFound: (hit) => found = hit);
    await tester.tap(find.byTooltip('Odstrani katastrsko občino'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Poljska ulica 15');
    await tester.pump(const Duration(milliseconds: 400));
    // The names load on a real background isolate.
    await tester.runAsync(() => Future.delayed(const Duration(seconds: 1)));
    await tester.pumpAndSettle();

    // An address row (the field holds the same text, so look for the
    // ListTile), and no "choose a KO for parcel 15" tile above it.
    final row = find.widgetWithText(ListTile, 'Poljska ulica 15');
    expect(row, findsOneWidget);
    expect(find.text('Kranj, 4000 Kranj'), findsOneWidget);
    expect(find.textContaining('izberite katastrsko'), findsNothing);
    expect(find.text('Ni zadetkov.'), findsNothing);

    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(found?.title, 'Poljska ulica 15');
    expect(found?.point.latitude, closeTo(46.24, 0.001));
    expect(find.text('Iskanje parcele'), findsNothing); // sheet closed

    // Words alone offer the street; tapping it fills the field.
    await open(tester, onAddressFound: (hit) => found = hit);
    await tester.enterText(find.byType(TextField), 'Jereb');
    await tester.pump(const Duration(milliseconds: 400));
    // Words alone also start the owner search on a background isolate.
    await tester.runAsync(() => Future.delayed(const Duration(seconds: 1)));
    await tester.pumpAndSettle();
    final street = find.widgetWithText(ListTile, 'Jerebova ulica');
    expect(street, findsOneWidget);
    await tester.tap(street);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.runAsync(() => Future.delayed(const Duration(seconds: 1)));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'Jerebova ulica, Kranj ',
    );
  });
}
