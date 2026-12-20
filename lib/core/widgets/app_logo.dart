import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/theme/index.dart';

/// The Autivo application logo shared across splash and auth screens.
///
/// Shared by the splash and auth screens so the `Hero(tag: 'app_logo')`
/// transition morphs between identical shapes instead of circle↔square.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 72, this.iconSize});

  final double size;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.22),
        border: Border.all(
          color: scheme.border.withValues(alpha: 0.9),
          width: 1.5,
        ),
        boxShadow: AppElevation.cardFor(theme.brightness),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular((size * 0.22) - 1.5),
        child: Image.asset(
          'assets/images/logo.jpeg',
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
