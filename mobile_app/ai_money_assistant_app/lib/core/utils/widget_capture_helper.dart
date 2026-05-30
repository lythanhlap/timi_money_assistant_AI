// chup anh widget cho pdf bgao cao
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

class WidgetCaptureHelper {
  static Future<Uint8List?> capturePng(
      GlobalKey key, {
        double pixelRatio = 3,
      }) async {
    final context = key.currentContext;
    if (context == null) return null;

    final boundary = context.findRenderObject();

    if (boundary is! RenderRepaintBoundary) {
      return null;
    }

    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

    return byteData?.buffer.asUint8List();
  }
}