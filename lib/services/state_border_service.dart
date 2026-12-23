import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:latlong2/latlong.dart';

/// The Slovenian state border from the bundled `assets/drzavna_meja.bin`
/// (GURS register of spatial units, every vertex, built by
/// `tools/parcels/build_border.py`).
class StateBorderService {
  StateBorderService._();
  static final StateBorderService instance = StateBorderService._();

  /// Points per piece: the map skips whole pieces that are off screen.
  static const _pieceLength = 500;

  Future<List<List<LatLng>>>? _pieces;

  /// The border as consecutive pieces; each starts at the last point of the
  /// one before it. Empty when the asset cannot be read.
  Future<List<List<LatLng>>> load() => _pieces ??= _load();

  Future<List<List<LatLng>>> _load() async {
    try {
      return decode(await rootBundle.load('assets/drzavna_meja.bin'));
    } catch (e) {
      debugPrint('State border failed to load: $e');
      _pieces = null; // the next layer tries again
      return const [];
    }
  }

  /// Decodes the `poly` blob layout of the parcels database (see
  /// `tools/parcels/README.md`), reading its parts as open lines.
  @visibleForTesting
  static List<List<LatLng>> decode(ByteData data) {
    if (data.getUint8(0) != 1) {
      throw const FormatException('Unknown border version');
    }
    final parts = data.getUint32(1, Endian.little);
    var offset = 5;
    final pieces = <List<LatLng>>[];
    for (var part = 0; part < parts; part++) {
      final count = data.getUint32(offset, Endian.little);
      offset += 4;
      final line = [
        for (var i = 0; i < count; i++)
          LatLng(
            data.getInt32(offset + i * 8 + 4, Endian.little) / 1e7,
            data.getInt32(offset + i * 8, Endian.little) / 1e7,
          ),
      ];
      offset += count * 8;
      for (var i = 0; i < line.length - 1; i += _pieceLength) {
        final end = i + _pieceLength + 1;
        pieces.add(line.sublist(i, end < line.length ? end : line.length));
      }
    }
    return pieces;
  }
}
