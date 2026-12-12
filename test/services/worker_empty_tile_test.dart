import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:gozdar/services/tile_cache_service.dart';

void main() {
  test('workerEmptyTile matches EMPTY_TILE in the worker', () {
    final js = File('worker/src/tiles.js').readAsStringSync();
    final b64 = RegExp(r"'(iVBOR[^']+)'").firstMatch(js)!.group(1)!;
    expect(base64Encode(workerEmptyTile), b64);
    expect(isWorkerEmptyTile(base64Decode(b64)), isTrue);
  });

  test('a real tile is not the empty one', () {
    final other = Uint8List.fromList(workerEmptyTile)..[100] ^= 1;
    expect(isWorkerEmptyTile(other), isFalse);
    expect(isWorkerEmptyTile(Uint8List(10)), isFalse);
  });
}
