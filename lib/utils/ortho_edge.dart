import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show compute;

/// Lowest channel value that still counts as the white of a no-data area.
/// The Croatian orthophotos are lossy, so their white is only nearly white.
const _whiteFloor = 232;

/// Stricter value for white entering from the tile's side, where the
/// transparent area it belongs to may lie in the next tile.
const _sideWhiteFloor = 250;

/// Fewest empty pixels that make an edge. A blown-out roof inside the photo
/// has a few pure white pixels that come back transparent too.
const _minEmpty = 64;

/// Pixels cut beyond the white, where it has bled into the photo.
const _trim = 2;

/// Pixels over which the photo then fades in.
const _feather = 6;

/// Cuts the white fringe off an orthophoto tile and fades its edge, so it
/// blends into the photo drawn underneath.
///
/// DGU's server makes only pure white transparent, which leaves a ragged
/// nearly white strip along the Croatian border. White is removed only where
/// it is connected to the transparent area, so white roofs stay.
///
/// [rgba] holds straight-alpha pixels and is changed in place. Returns false,
/// with nothing changed, for a tile without an edge (all photo or all empty).
bool cleanOrthoEdge(Uint8List rgba, int width, int height) {
  if (!_hasEdge(rgba, width * height)) return false;
  _cleanEdge(rgba, width, height);
  return true;
}

// Check just alpha before allocating the distance and flood-fill buffers.
bool _hasEdge(Uint8List rgba, int count) {
  var empty = 0;
  for (var i = 0; i < count; i++) {
    if (rgba[i * 4 + 3] == 0) empty++;
    if (empty >= _minEmpty && empty < i + 1) return true;
  }
  return false;
}

void _cleanEdge(Uint8List rgba, int width, int height) {
  final count = width * height;
  // Distance to the removed area in thirds of a pixel; 0 is removed.
  const far = 1 << 20;
  final distance = Int32List(count)..fillRange(0, count, far);
  final queue = Int32List(count);
  var tail = 0;
  for (var i = 0; i < count; i++) {
    if (rgba[i * 4 + 3] == 0) {
      distance[i] = 0;
      queue[tail++] = i;
    }
  }

  bool isWhite(int i, int floor) =>
      rgba[i * 4] >= floor &&
      rgba[i * 4 + 1] >= floor &&
      rgba[i * 4 + 2] >= floor;

  void seedSide(int i) {
    if (distance[i] != 0 && isWhite(i, _sideWhiteFloor)) {
      distance[i] = 0;
      queue[tail++] = i;
    }
  }

  for (var x = 0; x < width; x++) {
    seedSide(x);
    seedSide((height - 1) * width + x);
  }
  for (var y = 0; y < height; y++) {
    seedSide(y * width);
    seedSide(y * width + width - 1);
  }

  // Spread through the white connected to it.
  for (var head = 0; head < tail; head++) {
    final i = queue[head];
    final x = i % width;
    final y = i ~/ width;
    for (var ny = y - 1; ny <= y + 1; ny++) {
      if (ny < 0 || ny >= height) continue;
      for (var nx = x - 1; nx <= x + 1; nx++) {
        if (nx < 0 || nx >= width) continue;
        final n = ny * width + nx;
        if (distance[n] == 0 || !isWhite(n, _whiteFloor)) continue;
        distance[n] = 0;
        queue[tail++] = n;
      }
    }
  }

  // Two-pass 3-4 chamfer distance.
  void relax(int i, int from, int step) {
    final d = distance[from] + step;
    if (d < distance[i]) distance[i] = d;
  }

  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final i = y * width + x;
      if (x > 0) relax(i, i - 1, 3);
      if (y == 0) continue;
      relax(i, i - width, 3);
      if (x > 0) relax(i, i - width - 1, 4);
      if (x < width - 1) relax(i, i - width + 1, 4);
    }
  }
  for (var y = height - 1; y >= 0; y--) {
    for (var x = width - 1; x >= 0; x--) {
      final i = y * width + x;
      if (x < width - 1) relax(i, i + 1, 3);
      if (y == height - 1) continue;
      relax(i, i + width, 3);
      if (x < width - 1) relax(i, i + width + 1, 4);
      if (x > 0) relax(i, i + width - 1, 4);
    }
  }

  for (var i = 0; i < count; i++) {
    final fade = distance[i] - _trim * 3;
    if (fade >= _feather * 3) continue;
    final alpha = i * 4 + 3;
    rgba[alpha] = fade <= 0 ? 0 : rgba[alpha] * fade ~/ (_feather * 3);
  }
}

Uint8List _processEdge((Uint8List, int, int) pixels) {
  final (rgba, width, height) = pixels;
  _cleanEdge(rgba, width, height);
  // Raw pixels are read back as premultiplied.
  for (var i = 0; i < rgba.length; i += 4) {
    final alpha = rgba[i + 3];
    if (alpha == 255) continue;
    rgba[i] = rgba[i] * alpha ~/ 255;
    rgba[i + 1] = rgba[i + 1] * alpha ~/ 255;
    rgba[i + 2] = rgba[i + 2] * alpha ~/ 255;
  }
  return rgba;
}

/// Decode a single tile frame. The caller owns its image.
Future<ui.FrameInfo> decodeTileFrame(ui.Codec codec) async {
  try {
    return await codec.getNextFrame();
  } finally {
    codec.dispose();
  }
}

/// Leave [image] with the caller. A null result means use the original tile.
Future<ui.FrameInfo?> cleanedOrthoImage(
  ui.Image image, {
  Uint8List Function((Uint8List, int, int)) process = _processEdge,
}) async {
  ui.ImmutableBuffer? buffer;
  ui.ImageDescriptor? descriptor;
  try {
    final data = await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    );
    if (data == null) return null;
    final rgba = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );
    final width = image.width;
    final height = image.height;
    if (!_hasEdge(rgba, width * height)) return null;

    // Only send pixels to the isolate. The image stays on the UI isolate.
    final cleaned = await compute(process, (rgba, width, height));
    buffer = await ui.ImmutableBuffer.fromUint8List(cleaned);
    descriptor = ui.ImageDescriptor.raw(
      buffer,
      width: width,
      height: height,
      pixelFormat: ui.PixelFormat.rgba8888,
    );
    // The codec can read the buffer until the frame is decoded.
    return await decodeTileFrame(await descriptor.instantiateCodec());
  } catch (_) {
    // Cleanup is optional, even if the worker or raw decoder fails.
    return null;
  } finally {
    descriptor?.dispose();
    buffer?.dispose();
  }
}
