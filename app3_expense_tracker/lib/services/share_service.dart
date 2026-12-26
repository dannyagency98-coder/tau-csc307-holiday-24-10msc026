import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

abstract final class ShareService {
  static Future<void> file(
    BuildContext context, {
    required String name,
    required String type,
    required String content,
  }) {
    return _open(context, (origin) {
      return ShareParams(
        files: [XFile.fromData(utf8.encode(content), mimeType: type)],
        fileNameOverrides: [name],
        sharePositionOrigin: origin,
      );
    });
  }

  static Future<void> _open(
    BuildContext context,
    ShareParams Function(Rect origin) build,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final box = context.findRenderObject()! as RenderBox;
    final origin = box.localToGlobal(Offset.zero) & const Size(1, 1);
    try {
      await SharePlus.instance.share(build(origin));
    } on Object {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('The share menu could not open')),
        );
    }
  }
}
