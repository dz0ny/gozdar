import 'dart:typed_data';
import 'dart:ui' as ui;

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
  if (tail < _minEmpty || tail == count) return false;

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
  return true;
}

/// [image] with its edge cleaned by [cleanOrthoEdge], or null when it has no
/// edge. [image] is left for the caller to dispose.
Future<ui.FrameInfo?> cleanedOrthoImage(ui.Image image) async {
  final data = await image.toByteData(
    format: ui.ImageByteFormat.rawStraightRgba,
  );
  if (data == null) return null;
  final rgba = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  if (!cleanOrthoEdge(rgba, image.width, image.height)) return null;
  // Raw pixels are read back as premultiplied.
  for (var i = 0; i < rgba.length; i += 4) {
    final alpha = rgba[i + 3];
    if (alpha == 255) continue;
    rgba[i] = rgba[i] * alpha ~/ 255;
    rgba[i + 1] = rgba[i + 1] * alpha ~/ 255;
    rgba[i + 2] = rgba[i + 2] * alpha ~/ 255;
  }
  final buffer = await ui.ImmutableBuffer.fromUint8List(rgba);
  final descriptor = ui.ImageDescriptor.raw(
    buffer,
    width: image.width,
    height: image.height,
    pixelFormat: ui.PixelFormat.rgba8888,
  );
  final codec = await descriptor.instantiateCodec();
  // The pixels are read only now: release them after, not before.
  final frame = await codec.getNextFrame();
  codec.dispose();
  descriptor.dispose();
  buffer.dispose();
  return frame;
}
