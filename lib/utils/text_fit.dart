import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Whether side-by-side content should stack: the system text is enlarged, or
/// display zoom leaves a very narrow screen. Text itself is never shrunk or
/// capped; the layout makes room for it instead.
bool needsRoomyLayout(BuildContext context) =>
    hasLargeText(context) || MediaQuery.sizeOf(context).width < 340;

/// Whether the system text is clearly enlarged.
bool hasLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(16) >= 16 * 1.3;

/// Whether [text] fits [width] in [maxLines] lines at the system text size,
/// without breaking inside a word.
bool textFits(
  BuildContext context,
  String text, {
  required TextStyle? style,
  required double width,
  int maxLines = 1,
}) {
  var effective = DefaultTextStyle.of(context).style.merge(style);
  if (MediaQuery.boldTextOf(context)) {
    effective = effective.copyWith(fontWeight: FontWeight.bold);
  }
  final painter = TextPainter(
    text: TextSpan(text: text, style: effective),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: maxLines,
  )..layout(maxWidth: width);
  final fits = !painter.didExceedMaxLines && painter.minIntrinsicWidth <= width;
  painter.dispose();
  return fits;
}

/// How much markers and the numbers in them grow on the map with the system
/// text. Limited, unlike other text: bigger dots would cover the boundary
/// they mark, and the map itself can be zoomed.
double mapMarkerScale(BuildContext context) =>
    (MediaQuery.textScalerOf(context).scale(16) / 16).clamp(1.0, 1.6);

/// Width of the longest word in [text] at the system text size: the least a
/// box needs so that no word is broken.
double longestWordWidth(
  BuildContext context,
  String text, {
  required TextStyle? style,
}) {
  var effective = DefaultTextStyle.of(context).style.merge(style);
  if (MediaQuery.boldTextOf(context)) {
    effective = effective.copyWith(fontWeight: FontWeight.bold);
  }
  var width = 0.0;
  for (final word in text.split(' ')) {
    final painter = TextPainter(
      text: TextSpan(text: word, style: effective),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    width = math.max(width, painter.width);
    painter.dispose();
  }
  return width.ceilToDouble();
}
