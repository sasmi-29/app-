import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../theme/app_colors.dart';

class TevoraLogo extends StatelessWidget {
  const TevoraLogo({
    super.key,
    this.showTagline = false,
    this.iconSize = 36,
    this.compact = false,
  });

  final bool showTagline;
  final double iconSize;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final mark = Container(
      width: iconSize,
      height: iconSize,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(iconSize * 0.28),
      ),
      child: Icon(
        Icons.groups_rounded,
        color: Colors.white,
        size: iconSize * 0.56,
      ),
    );

    if (compact) {
      return Semantics(
        label: '${AppConstants.appName} neighbourhood sports hub',
        image: true,
        child: mark,
      );
    }

    return Semantics(
      label: '${AppConstants.appName} neighbourhood sports hub',
      child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppConstants.appName,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
            if (showTagline)
              Text(
                'Neighbourhood hub',
                style: textTheme.bodySmall,
              ),
          ],
        ),
      ],
      ),
    );
  }
}
