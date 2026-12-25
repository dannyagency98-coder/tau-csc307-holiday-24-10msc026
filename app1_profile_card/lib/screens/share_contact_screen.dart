import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/student.dart';
import '../theme/app_theme.dart';
import '../theme/card_colors.dart';
import '../utils/contact_card_format.dart';
import '../widgets/engraved_pattern.dart';
import '../widgets/qr_code_view.dart';

class ShareContactScreen extends StatelessWidget {
  const ShareContactScreen({super.key, required this.student});

  final Student student;

  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final details =
        '${student.fullName}\n${student.phone}\n${student.email}\n'
        'github.com/${student.github}';
    await Clipboard.setData(ClipboardData(text: details));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Contact details copied')));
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
      body: Stack(
        children: [
          const Positioned.fill(child: EngravedPattern()),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Scan to save my contact',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 36,
                          height: 1.05,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 24),
                      _buildCode(),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: colors.accent,
                          foregroundColor: AppColors.ink,
                        ),
                        onPressed: () => _copy(context),
                        icon: const Icon(Icons.copy_rounded),
                        label: const Text('Copy contact details'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCode() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          QrCodeView(data: toVCard(student), color: AppColors.ink),
          const SizedBox(height: 24),
          Text(
            student.fullName,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 24,
              height: 1.1,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${student.department}, ${student.level}',
            style: const TextStyle(color: AppColors.inkSoft, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
