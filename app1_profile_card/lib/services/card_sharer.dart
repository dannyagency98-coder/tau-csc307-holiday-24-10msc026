import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';

abstract final class CardSharer {
  static Future<Uint8List> capture(RenderRepaintBoundary boundary) async {
    final image = await boundary.toImage(pixelRatio: 3);
    final data = await image.toByteData(format: ImageByteFormat.png);
    image.dispose();
    return data!.buffer.asUint8List();
  }

  static Future<void> share(Uint8List picture, String name, Rect origin) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(picture, mimeType: 'image/png')],
        fileNameOverrides: [name],
        sharePositionOrigin: origin,
      ),
    );
  }
}
