import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gozdar/l10n/l10n.dart';
import 'package:gozdar/models/map_location.dart';
import 'package:gozdar/widgets/secnja_marking_panel.dart';

void main() {
  Future<List<String>> pumpPanel(
    WidgetTester tester, {
    required bool share,
  }) async {
    final calls = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('sl'),
        home: Scaffold(
          body: SecnjaMarkingPanel(
            title: '1132/1',
            count: 3,
            species: const ['Smreka'],
            selectedSpecies: null,
            onSpeciesSelected: (_) {},
            onAddSpecies: () {},
            onUndo: null,
            onMark: () {},
            onLocate: () {},
            onFinish: () {},
            onShare: share ? () => calls.add('share') : null,
            marks: [
              MapLocation(
                id: 7,
                name: 'Smreka 1',
                latitude: 46,
                longitude: 14,
                type: LocationType.secnja,
              ),
            ],
            onShowMark: (m) => calls.add('show ${m.name}'),
            onDeleteMark: (m) => calls.add('delete ${m.name}'),
          ),
        ),
      ),
    );
    return calls;
  }

  testWidgets('Deli sekaču shows in the panel and shares', (tester) async {
    final calls = await pumpPanel(tester, share: true);
    await tester.tap(find.text('Deli sekaču'));
    expect(calls, ['share']);
  });

  testWidgets('no share button without a parcel or trees', (tester) async {
    await pumpPanel(tester, share: false);
    expect(find.text('Deli sekaču'), findsNothing);
  });

  testWidgets('swiping the panel up shows the marked trees', (tester) async {
    final calls = await pumpPanel(tester, share: false);
    expect(find.text('Smreka 1'), findsNothing);
    await tester.fling(find.text('1132/1'), const Offset(0, -200), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Smreka 1'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.tap(find.text('Smreka 1'));
    await tester.pumpAndSettle();
    expect(calls, ['delete Smreka 1', 'show Smreka 1']);
    expect(find.text('Smreka 1'), findsNothing);
  });
}
