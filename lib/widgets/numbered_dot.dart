import 'package:material_ui/material_ui.dart';

import '../utils/text_fit.dart';

/// Round map marker with a white ring and a number, for boundary and
/// measuring points. It grows with the system text ([mapMarkerScale]), and a
/// long number shrinks to stay inside the ring.
class NumberedDot extends StatelessWidget {
  final int number;
  final Color color;

  /// Diameter and font size at the normal text size.
  final double size;
  final double fontSize;
  final double borderWidth;

  const NumberedDot({
    super.key,
    required this.number,
    required this.color,
    required this.size,
    required this.fontSize,
    this.borderWidth = 2,
  });

  @override
  Widget build(BuildContext context) {
    final scale = mapMarkerScale(context);
    return Container(
      width: size * scale,
      height: size * scale,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: borderWidth),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '$number',
          textScaler: TextScaler.linear(scale),
          style: TextStyle(
            color: Colors.white,
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
