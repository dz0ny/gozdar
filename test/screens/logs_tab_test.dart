import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gozdar/l10n/l10n.dart';
import 'package:gozdar/models/log_entry.dart';
import 'package:gozdar/providers/logs_provider.dart';
import 'package:gozdar/screens/logs_tab.dart';
import 'package:gozdar/widgets/log_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Logs extends LogsNotifier {
  @override
  LogsState build() => LogsState(
    logEntries: [
      for (var i = 1; i <= 300; i++)
        LogEntry(id: i, volume: 1, species: i <= 150 ? 'Bukev' : 'Smreka'),
    ],
    totalVolume: 300,
  );

  void add() {
    state = state.copyWith(
      lastAddedId: 301,
      logEntries: [
        LogEntry(id: 301, volume: 1, species: 'Smreka'),
        ...state.logEntries,
      ],
      totalVolume: 301,
    );
  }
}

void main() {
  testWidgets('builds logs lazily and reveals a new log in a distant group', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final logs = _Logs();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [logsNotifierProvider.overrideWith(() => logs)],
        child: const MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('sl'),
          home: LogsTab(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final cards = find.byType(LogCard, skipOffstage: false);
    expect(cards.evaluate().length, inInclusiveRange(1, 50));
    expect(
      find.text(L10n.current.logsGroupSummary(150, '150,00')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey(151)), findsNothing);

    logs.add();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('log_301')).hitTestable(), findsOneWidget);
    expect(
      find.text(L10n.current.logsGroupSummary(151, '151,00')),
      findsOneWidget,
    );
    expect(cards.evaluate().length, lessThan(50));
  });
}
