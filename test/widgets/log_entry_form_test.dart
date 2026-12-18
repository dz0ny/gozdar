import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gozdar/l10n/l10n.dart';
import 'package:gozdar/models/log_entry.dart';
import 'package:gozdar/widgets/log_entry_form.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final entry in [
    LogEntry(id: 1, volume: 0.12345, notes: 'Old'),
    LogEntry(
      id: 2,
      diameter: 32.54,
      length: 4.256,
      volume: 0.35391,
      notes: 'Old',
    ),
  ]) {
    final mode = entry.diameter == null ? 'volume only' : 'dimensions';
    testWidgets('editing only notes preserves exact values ($mode)', (
      tester,
    ) async {
      final saved = <LogEntry>[];
      final router = GoRouter(
        initialLocation: '/edit',
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const SizedBox(),
            routes: [
              GoRoute(
                path: 'edit',
                builder: (_, _) =>
                    LogEntryForm(logEntry: entry, onSave: saved.add),
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('sl'),
        ),
      );
      await tester.pumpAndSettle();

      final notes = find.widgetWithText(TextFormField, 'Old');
      await tester.scrollUntilVisible(
        notes,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(notes, 'Updated');
      await tester.tap(find.byIcon(Icons.check));
      await tester.pumpAndSettle();

      expect(saved.single.notes, 'Updated');
      expect(saved.single.volume, entry.volume);
      expect(saved.single.diameter, entry.diameter);
      expect(saved.single.length, entry.length);
    });
  }
}
