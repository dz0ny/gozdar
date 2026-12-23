import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import 'ortho_edge.dart';

/// A tile image with the white fringe cut off its edge ([cleanOrthoEdge]).
///
/// Only the decoded picture changes: [inner] still loads and caches the
/// original bytes, and the image cache keeps it under [inner]'s own key, so
/// a failed or cancelled tile is evicted and tried again as usual.
class OrthoEdgeImage extends ImageProvider<Object> {
  const OrthoEdgeImage(this.inner);

  final ImageProvider<Object> inner;

  @override
  Future<Object> obtainKey(ImageConfiguration configuration) =>
      inner.obtainKey(configuration);

  @override
  ImageStreamCompleter loadImage(Object key, ImageDecoderCallback decode) =>
      inner.loadImage(key, (buffer, {getTargetSize}) async {
        final codec = await decode(buffer, getTargetSize: getTargetSize);
        final frame = await decodeTileFrame(codec);
        final cleaned = await cleanedOrthoImage(frame.image);
        if (cleaned == null) return _DecodedFrame(frame);
        frame.image.dispose();
        return _DecodedFrame(cleaned);
      });

  @override
  bool operator ==(Object other) =>
      other is OrthoEdgeImage && other.inner == inner;

  @override
  int get hashCode => Object.hash(OrthoEdgeImage, inner);
}

/// Hands on a frame that is already decoded.
class _DecodedFrame implements ui.Codec {
  _DecodedFrame(this._frame);

  ui.FrameInfo? _frame;

  @override
  int get frameCount => 1;

  @override
  int get repetitionCount => 0;

  @override
  Future<ui.FrameInfo> getNextFrame() async {
    final frame = _frame!;
    _frame = null;
    return frame;
  }

  @override
  void dispose() {
    // The tile may be cancelled before the first frame is requested.
    _frame?.image.dispose();
    _frame = null;
  }
}
