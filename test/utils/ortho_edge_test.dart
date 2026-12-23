import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gozdar/models/map_layer.dart';
import 'package:gozdar/utils/ortho_edge.dart';
import 'package:gozdar/utils/ortho_edge_image.dart';

const size = 64;

/// Empty left of [empty], nearly white up to [white], photo beyond.
Uint8List tile({int empty = 10, int white = 18}) {
  final rgba = Uint8List(size * size * 4);
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      final pixel = x < empty
          ? const [0, 0, 0, 0]
          : x < white
          ? const [254, 255, 253, 255]
          : const [100, 120, 80, 255];
      rgba.setAll((y * size + x) * 4, pixel);
    }
  }
  return rgba;
}

int alphaAt(Uint8List rgba, int x, int y) => rgba[(y * size + x) * 4 + 3];

void setPixel(Uint8List rgba, int x, int y, List<int> pixel) =>
    rgba.setAll((y * size + x) * 4, pixel);

Future<ui.Image> load(ImageProvider provider) {
  final done = Completer<ui.Image>();
  provider
      .resolve(ImageConfiguration.empty)
      .addListener(
        ImageStreamListener(
          (info, _) => done.complete(info.image),
          onError: done.completeError,
        ),
      );
  return done.future;
}

Future<ui.Image> imageOf(Uint8List rgba) {
  final done = Completer<ui.Image>();
  ui.decodeImageFromPixels(
    rgba,
    size,
    size,
    ui.PixelFormat.rgba8888,
    done.complete,
  );
  return done.future;
}

Future<Uint8List> pngOf(Uint8List rgba) async {
  final image = await imageOf(rgba);
  try {
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    return png!.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}

Uint8List _fail((Uint8List, int, int) pixels) => throw StateError('worker');
Uint8List _unchanged((Uint8List, int, int) pixels) => pixels.$1;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('white next to the empty area goes, the photo fades in', () {
    final rgba = tile();
    expect(cleanOrthoEdge(rgba, size, size), isTrue);
    for (var x = 0; x < 20; x++) {
      expect(alphaAt(rgba, x, 30), 0, reason: 'x=$x');
    }
    for (var x = 20; x < 25; x++) {
      expect(alphaAt(rgba, x, 30), lessThan(alphaAt(rgba, x + 1, 30)));
    }
    expect(alphaAt(rgba, 26, 30), 255);
  });

  test('a white roof inside the photo stays', () {
    final rgba = tile();
    for (var y = 30; y < 40; y++) {
      for (var x = 40; x < 50; x++) {
        setPixel(rgba, x, y, const [255, 255, 254, 255]);
      }
    }
    cleanOrthoEdge(rgba, size, size);
    expect(alphaAt(rgba, 45, 35), 255);
  });

  test('a few empty pixels on a roof are not an edge', () {
    final rgba = tile(empty: 0, white: 8);
    setPixel(rgba, 4, 4, const [0, 0, 0, 0]);
    final before = Uint8List.fromList(rgba);
    expect(cleanOrthoEdge(rgba, size, size), isFalse);
    expect(rgba, before);
  });

  test('all photo and all empty tiles are left alone', () {
    expect(cleanOrthoEdge(tile(empty: 0, white: 0), size, size), isFalse);
    expect(cleanOrthoEdge(tile(empty: size), size, size), isFalse);
  });

  test(
    'only tiles with at least 64 empty pixels and some photo go to the worker',
    () async {
      final almost = tile(empty: 1, white: 1);
      setPixel(almost, 0, 0, const [100, 120, 80, 255]);
      for (final rgba in [tile(empty: 0), tile(empty: size), almost]) {
        final image = await imageOf(rgba);
        addTearDown(image.dispose);
        expect(await cleanedOrthoImage(image, process: _unchanged), isNull);
      }
      final edge = await imageOf(tile(empty: 1, white: 1));
      addTearDown(edge.dispose);
      final frame = await cleanedOrthoImage(edge, process: _unchanged);
      expect(frame, isNotNull);
      frame!.image.dispose();
    },
  );

  test('worker failure leaves the original tile usable', () async {
    final rgba = tile();
    final image = await imageOf(rgba);
    addTearDown(image.dispose);
    expect(await cleanedOrthoImage(image, process: _fail), isNull);
    final original = await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    );
    expect(original!.buffer.asUint8List(), rgba);
  });

  test('the tile image is cleaned while its cache key stays', () async {
    final inner = MemoryImage(await pngOf(tile()));
    final provider = OrthoEdgeImage(inner);
    expect(await provider.obtainKey(ImageConfiguration.empty), inner);
    final image = await load(provider);
    addTearDown(image.dispose);
    final data = await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    );
    final rgba = data!.buffer.asUint8List();
    expect(alphaAt(rgba, 14, 30), 0);
    final faded = (30 * size + 23) * 4;
    expect(rgba[faded + 3], 170, reason: '4 of 6 px into the fade');
    expect(rgba[faded + 1], closeTo(120, 3), reason: 'colour is kept');
    expect(alphaAt(rgba, 40, 30), 255);
  });

  test('a tile without an edge still loads', () async {
    final image = await load(
      OrthoEdgeImage(MemoryImage(await pngOf(tile(empty: 0, white: 0)))),
    );
    addTearDown(image.dispose);
    expect(image.width, size);
  });

  test('only the HR 2019/20 orthophoto is cleaned', () {
    String url(MapLayer layer) =>
        layer.resolveUrlTemplate('https://example.com')!;
    expect(MapLayer.hasWhiteFringe(url(MapLayer.hrDof2019)), isTrue);
    for (final layer in [
      MapLayer.hrDof2021,
      MapLayer.hrDof2023,
      MapLayer.ortofoto,
    ]) {
      expect(MapLayer.hasWhiteFringe(url(layer)), isFalse);
    }
  });
}
