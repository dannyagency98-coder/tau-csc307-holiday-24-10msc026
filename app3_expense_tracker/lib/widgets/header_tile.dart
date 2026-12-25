import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'share_bar.dart';

class HeaderTile extends StatelessWidget {
  const HeaderTile({
    super.key,
    required this.icon,
    required this.title,
    required this.detail,
    required this.progress,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String detail;
  final double? progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final share = progress;
    return Material(
      color: AppColors.plumDeep,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: AppColors.peach, size: 22),
              const SizedBox(height: 10),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                detail,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.rose, fontSize: 14),
              ),
              if (share != null) ...[
                const SizedBox(height: 10),
                ShareBar(
                  share: share,
                  height: 7,
                  color: AppColors.peach,
                  track: AppColors.plum,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
