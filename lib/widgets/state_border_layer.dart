import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../services/state_border_service.dart';

/// The state border ("Državna meja" overlay) as a yellow line, drawn from
/// the bundled geometry.
class StateBorderLayer extends StatefulWidget {
  const StateBorderLayer({super.key});

  @override
  State<StateBorderLayer> createState() => _StateBorderLayerState();
}

class _StateBorderLayerState extends State<StateBorderLayer> {
  /// Built once: the layer keeps its projected points while these stay.
  List<Polyline> _lines = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final pieces = await StateBorderService.instance.load();
    if (!mounted) return;
    setState(() => _lines = [for (final p in pieces) _line(p)]);
  }

  static Polyline _line(List<LatLng> points) => Polyline(
    points: points,
    color: const Color(0xFFFFEB3B),
    strokeWidth: 4,
    // Dark casing, or yellow disappears on the light base maps.
    borderColor: const Color(0xB3000000),
    borderStrokeWidth: 1.5,
  );

  @override
  Widget build(BuildContext context) => _lines.isEmpty
      ? const SizedBox.shrink()
      : PolylineLayer(polylines: _lines);
}
