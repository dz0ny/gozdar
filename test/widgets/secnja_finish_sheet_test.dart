import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gozdar/l10n/l10n.dart';
import 'package:gozdar/widgets/secnja_finish_sheet.dart';

void main() {
  Future<SecnjaFinishChoice?> pick(WidgetTester tester, String button) async {
    SecnjaFinishChoice? result;
    var closed = false;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('sl'),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await SecnjaFinishSheet.show(
                context,
                marked: 3,
                parcelLabel: '1234/5',
              );
              closed = true;
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Označena 3 drevesa'), findsOneWidget);
    await tester.tap(find.text(button));
    await tester.pumpAndSettle();
    expect(closed, isTrue);
    return result;
  }

  testWidgets('Deli sekaču picks share', (tester) async {
    expect(await pick(tester, 'Deli sekaču'), SecnjaFinishChoice.share);
  });

  testWidgets('Odpri parcelo picks the parcel', (tester) async {
    expect(await pick(tester, 'Odpri parcelo'), SecnjaFinishChoice.openParcel);
  });

  testWidgets('Kasneje picks nothing', (tester) async {
    expect(await pick(tester, 'Kasneje'), isNull);
  });
}
