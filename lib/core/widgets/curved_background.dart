import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/theme/racing_theme.dart';

class CurvedBackground extends StatelessWidget {
  const CurvedBackground({
    required this.child,
    super.key,
    this.height = 280,
    this.showDecoration = true,
    this.enableAnimation = true,
  });

  final Widget child;
  final double height;
  final bool showDecoration;
  final bool enableAnimation;

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(gradient: AppGradients.surfaceWash(scheme)),
          ),
        ),
        if (showDecoration)
          Positioned(
            top: -height * 0.35,
            left: -40,
            right: -40,
            child: IgnorePointer(
              child: Container(
                height: height,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [scheme.primary.withValues(alpha: 0.18), const Color(0x00000000)],
                  ),
                ),
              ),
            ),
          ),
        child,
      ],
    );
  }
}