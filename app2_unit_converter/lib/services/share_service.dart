import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

abstract final class ShareService {
  static Future<void> text(BuildContext context, String text) {
    return _open(context, (origin) {
      return ShareParams(text: text, sharePositionOrigin: origin);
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
