import 'package:material_ui/material_ui.dart';

import '../utils/formats.dart';

/// How much of the parcel's cut allowance is used: percent over a bar.
class WoodUsedGauge extends StatelessWidget {
  final double percent;

  const WoodUsedGauge({super.key, required this.percent});

  @override
  Widget build(BuildContext context) {
    final color = percent >= 100
        ? Colors.red.shade200
        : percent >= 80
        ? Colors.orange
        : Colors.green.shade300;
    return IntrinsicWidth(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 50),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${Fmt.num(percent, 0)} %',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: percent / 100,
                minHeight: 4,
                backgroundColor: Colors.white12,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
