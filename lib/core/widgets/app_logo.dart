import 'package:flutter/widgets.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/theme/index.dart';

/// The Autivo brand mark: a gradient rounded-square with the car glyph.
///
/// Shared by the splash and auth screens so the `Hero(tag: 'app_logo')`
/// transition morphs between identical shapes instead of circle↔square.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 72, this.iconSize});

  final double size;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppGradients.primary,
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: 0.35),
            blurRadius: AppElevation.heroBlur,
            offset: const Offset(0, AppSpacing.sm),
          ),
        ],
      ),
      child: Center(
        child: HugeIcon(
          icon: HugeIcons.strokeRoundedCar01,
          color: scheme.primaryForeground,
          size: iconSize ?? size * 0.5,
        ),
      ),
    );
  }
}