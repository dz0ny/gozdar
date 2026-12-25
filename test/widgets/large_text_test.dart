import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gozdar/models/cut_entry.dart';
import 'package:gozdar/models/log_entry.dart';
import 'package:gozdar/models/map_location.dart';
import 'package:gozdar/models/parcel.dart';
import 'package:gozdar/providers/logs_provider.dart';
import 'package:gozdar/screens/logs_tab.dart';
import 'package:gozdar/widgets/cut_entry_dialog.dart';
import 'package:gozdar/widgets/log_entry_form.dart';
import 'package:gozdar/widgets/navigate_to_sheet.dart';
import 'package:gozdar/widgets/navigation_compass_dialog.dart';
import 'package:gozdar/widgets/saved_locations_sheet.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../large_text.dart';

class _Logs extends LogsNotifier {
  _Logs(this.count);
  final int count;

  @override
  LogsState build() => LogsState(
    logEntries: [
      for (var i = 1; i <= count; i++)
        LogEntry(id: i, volume: 1.25, species: i.isEven ? 'Bukev' : 'Smreka'),
    ],
    totalVolume: count * 1.25,
  );
}

void main() {
  setUpAll(loadRoboto);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  // Scrolls to the widget and checks that a tap would land on it.
  Future<void> reach(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump(const Duration(milliseconds: 500));
    expect(finder.hitTestable(), findsOneWidget);
  }

  for (final locale in ['sl', 'hr']) {
    for (final scale in [1.0, 1.3, 2.0, 3.1]) {
      group('$locale at $scale', () {
        testWidgets('compass: ending the navigation can be reached', (
          tester,
        ) async {
          await pumpScaled(
            tester,
            Scaffold(
              body: NavigationCompassDialog(
                targetLocation: const LatLng(46.12345, 14.12345),
                targetName: 'Mejnik pri stari smreki',
                onEndNavigation: () {},
              ),
            ),
            scale: scale,
            locale: locale,
          );
          await tester.pump(const Duration(milliseconds: 100));
          await reach(tester, find.byIcon(Icons.wrong_location_outlined));
          // Degrees, minutes and seconds are the longer format.
          await reach(tester, find.byIcon(Icons.swap_horiz));
          await tester.tap(find.byIcon(Icons.swap_horiz));
          await tester.pump();
          await tester.pumpWidget(const SizedBox());
        });

        testWidgets('navigate-to sheet: the last option can be reached', (
          tester,
        ) async {
          await pumpScaled(
            tester,
            Scaffold(
              body: NavigateToSheet(
                destination: const LatLng(46, 14),
                name: 'Parcela 1234/56',
                onInAppNavigation: () {},
              ),
            ),
            scale: scale,
            locale: locale,
          );
          await reach(tester, find.byIcon(Icons.copy));
        });

        testWidgets('saved locations fit', (tester) async {
          await pumpScaled(
            tester,
            Scaffold(
              body: SavedLocationsSheet(
                parcels: [
                  Parcel(
                    id: 1,
                    name: 'Bukovje nad staro cesto',
                    owner: 'Janez Novak Kovačič',
                    cadastralMunicipality: 1650,
                    polygon: const [
                      LatLng(46, 14),
                      LatLng(46.01, 14),
                      LatLng(46.01, 14.01),
                      LatLng(46, 14.01),
                    ],
                  ),
                ],
                locations: [
                  MapLocation(
                    id: 1,
                    name: 'Smreka 1',
                    latitude: 46.005,
                    longitude: 14.005,
                    type: LocationType.secnja,
                    parcelId: 1,
                  ),
                  MapLocation(
                    id: 2,
                    name: 'Izvir pri lovski koči',
                    latitude: 10,
                    longitude: 10,
                  ),
                ],
                logs: const [],
                onNavigate: (_) {},
                onEdit: (_) {},
                onDelete: (_) {},
                onAddByCoordinates: () {},
                onOpenParcel: (_) {},
              ),
            ),
            scale: scale,
            locale: locale,
          );
          await tester.pumpAndSettle();
        });

        testWidgets('cut dialog: saving works above the keyboard', (
          tester,
        ) async {
          await pumpScaled(
            tester,
            Scaffold(
              body: CutEntryDialog(
                initial: CutEntry(
                  parcelId: 1,
                  createdAt: DateTime(2026, 12, 25),
                ),
              ),
            ),
            scale: scale,
            locale: locale,
          );
          tester.view.viewInsets = const FakeViewPadding(bottom: 280);
          await tester.pumpAndSettle();
          await reach(tester, find.byType(FilledButton));
        });

        testWidgets('log form fits', (tester) async {
          await pumpScaled(
            tester,
            const LogEntryForm(),
            scale: scale,
            locale: locale,
          );
          await tester.pumpAndSettle();
          await tester.enterText(find.byType(TextFormField).at(0), '40');
          // Fields below the screen are not built yet.
          final length = find.byIcon(Icons.height);
          await tester.scrollUntilVisible(
            length,
            100,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.enterText(
            find.ancestor(of: length, matching: find.byType(TextFormField)),
            '4',
          );
          await tester.pumpAndSettle();
          await tester.drag(find.byType(ListView), const Offset(0, -400));
          await tester.pumpAndSettle();
        });

        for (final count in [0, 40]) {
          testWidgets('logs tab with $count logs: a log can be added', (
            tester,
          ) async {
            await pumpScaled(
              tester,
              ProviderScope(
                overrides: [
                  logsNotifierProvider.overrideWith(() => _Logs(count)),
                ],
                child: const LogsTab(),
              ),
              scale: scale,
              locale: locale,
            );
            await tester.pumpAndSettle();
            await tester.enterText(find.byType(TextFormField).first, '139,5');
            await tester.enterText(find.byType(TextFormField).last, '12,5');
            await tester.pumpAndSettle();
            // The number is whole, not scrolled inside a too narrow field.
            final number = tester.state<EditableTextState>(
              find.byType(EditableText).first,
            );
            expect(
              number.renderEditable.getMaxIntrinsicWidth(double.infinity),
              lessThanOrEqualTo(number.renderEditable.size.width + 1),
            );
            await reach(tester, find.byType(FilledButton));
            // And with the keyboard open.
            tester.view.viewInsets = const FakeViewPadding(bottom: 280);
            await tester.pumpAndSettle();
            await reach(tester, find.byType(FilledButton));
            await reach(tester, find.byType(TextFormField).first);
          });
        }
      });
    }
  }
}
