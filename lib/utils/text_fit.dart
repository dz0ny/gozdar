import 'package:flutter/widgets.dart';

/// Whether side-by-side content should stack: the system text is enlarged, or
/// display zoom leaves a very narrow screen. Text itself is never shrunk or
/// capped; the layout makes room for it instead.
bool needsRoomyLayout(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(16) >= 16 * 1.3 ||
    MediaQuery.sizeOf(context).width < 340;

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
