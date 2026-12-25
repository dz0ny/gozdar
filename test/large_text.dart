import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gozdar/l10n/l10n.dart';
import 'package:gozdar/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Real glyph widths: the default test font draws every letter as a square,
/// so nothing would fit even at the normal text size.
Future<void> loadRoboto() async {
  final loader = FontLoader('Roboto');
  for (final name in ['Regular', 'Bold']) {
    final bytes = File('assets/fonts/Roboto-$name.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

/// Pumps [home] as a phone of [size] with the system text at [scale]. A row
/// or column that overflows fails the test by itself.
Future<void> pumpScaled(
  WidgetTester tester,
  Widget home, {
  double scale = 1,
  Size size = const Size(320, 640),
  String locale = 'sl',
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.greenTheme,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: Locale(locale),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: home,
    ),
  );
  await tester.pump();
}

/// Fails when a text is cut short (an ellipsis or a dropped line) or runs
/// past the sides of the screen. Neither is reported as an overflow.
/// Icons are texts too, but always fit.
void expectNoCutText(
  WidgetTester tester,
  Finder root, {
  Set<String> except = const {},
}) {
  final screen = tester.view.physicalSize.width;
  for (final element
      in find
          .descendant(of: root, matching: find.byType(RichText))
          .evaluate()) {
    final paragraph = element.renderObject! as RenderParagraph;
    final text = paragraph.text.toPlainText();
    if (except.contains(text)) continue;
    expect(paragraph.didExceedMaxLines, isFalse, reason: 'cut short: "$text"');
    if (Scrollable.maybeOf(element, axis: Axis.horizontal) != null) continue;
    final left = paragraph.localToGlobal(Offset.zero).dx;
    expect(left, greaterThanOrEqualTo(-0.5), reason: 'off screen: "$text"');
    expect(
      left + paragraph.size.width,
      lessThanOrEqualTo(screen + 0.5),
      reason: 'off screen: "$text"',
    );
  }
}
