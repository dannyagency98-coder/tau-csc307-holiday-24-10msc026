import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/student.dart';
import '../services/card_sharer.dart';
import '../theme/app_theme.dart';
import '../theme/card_colors.dart';
import '../widgets/id_card_back.dart';
import '../widgets/id_card_front.dart';

typedef SharePicture = Future<void> Function(
  Uint8List picture,
  String name,
  Rect origin,
);

class ShareCardScreen extends StatefulWidget {
  const ShareCardScreen({
    super.key,
    required this.student,
    this.onShare = CardSharer.share,
  });

  final Student student;
  final SharePicture onShare;

  @override
  State<ShareCardScreen> createState() => _ShareCardScreenState();
}

class _ShareCardScreenState extends State<ShareCardScreen> {
  final _pictureKey = GlobalKey();
  var _isSharing = false;

  Future<void> _share() async {
    final messenger = ScaffoldMessenger.of(context);
    final boundary =
        _pictureKey.currentContext!.findRenderObject()!
            as RenderRepaintBoundary;
    final origin = boundary.localToGlobal(Offset.zero) & const Size(1, 1);
    final name =
        '${widget.student.fullName.trim().replaceAll(RegExp(r'\s+'), '_')}'
        '_ID.png';
    setState(() => _isSharing = true);
    try {
      final picture = await CardSharer.capture(boundary);
      await widget.onShare(picture, name, origin);
    } on Object {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('The picture could not be shared')),
        );
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = CardColors.of(context);
    return Scaffold(
      backgroundColor: colors.deep,
      appBar: AppBar(
        backgroundColor: colors.deep,
        foregroundColor: Colors.white,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        scrolledUnderElevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Share your card',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      height: 1.05,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'One picture with both sides.',
                    style: TextStyle(color: colors.soft, fontSize: 17),
                  ),
                  const SizedBox(height: 24),
                  FittedBox(child: _buildPicture(colors)),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.accent,
                      foregroundColor: AppColors.ink,
                    ),
                    onPressed: _isSharing ? null : _share,
                    icon: const Icon(Icons.ios_share_rounded),
                    label: const Text('Share picture'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPicture(CardColors colors) {
    return RepaintBoundary(
      key: _pictureKey,
      child: ColoredBox(
        color: colors.soft,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(32, 32, 32, 48),
          child: MediaQuery.withNoTextScaling(
            child: Row(
              spacing: 24,
              children: [
                IdCardFront(student: widget.student),
                IdCardBack(student: widget.student),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
