import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/theme/racing_theme.dart';
import '../../l10n/translations/strings.g.dart';
import 'app_button.dart';
import 'app_card.dart';
import 'app_spacing.dart';

class AppLoader extends StatefulWidget {
  const AppLoader({super.key, this.size = 24, this.color});

  final double size;
  final Color? color;

  @override
  State<AppLoader> createState() => _AppLoaderState();
}

class _AppLoaderState extends State<AppLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    final color = widget.color ?? scheme.primary;
    return RepaintBoundary(
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return Transform.rotate(
              angle: _controller.value * math.pi * 2,
              child: CustomPaint(
                painter: _SpinnerPainter(color: color),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SpinnerPainter extends CustomPainter {
  const _SpinnerPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = (size.width * 0.12).clamp(2.0, 3.5);
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = color;
    final bg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = color.withValues(alpha: 0.18);
    final inset = stroke / 2;
    final arcRect = rect.deflate(inset);
    canvas.drawArc(arcRect, 0, math.pi * 2, false, bg);
    canvas.drawArc(arcRect, -math.pi / 2, math.pi * 1.2, false, paint);
  }

  @override
  bool shouldRepaint(covariant _SpinnerPainter oldDelegate) =>
      oldDelegate.color != color;
}

class AppSkeleton extends StatefulWidget {
  const AppSkeleton({
    super.key,
    this.width,
    this.height,
    this.borderRadius,
    this.shape = BoxShape.rectangle,
  });

  final double? width;
  final double? height;
  final BorderRadiusGeometry? borderRadius;
  final BoxShape shape;

  @override
  State<AppSkeleton> createState() => _AppSkeletonState();
}

class _AppSkeletonState extends State<AppSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          final base = scheme.muted;
          final highlight = Color.alphaBlend(
            scheme.foreground.withValues(alpha: 0.06),
            scheme.muted,
          );
          return Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              shape: widget.shape,
              borderRadius: widget.shape == BoxShape.circle
                  ? null
                  : (widget.borderRadius ??
                        BorderRadius.circular(AppRadius.badge)),
              color: Color.lerp(base, highlight, t),
            ),
          );
        },
      ),
    );
  }
}

class CardSkeleton extends StatelessWidget {
  const CardSkeleton({super.key, this.hasImage = false});

  final bool hasImage;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasImage) ...[
            const AppSkeleton(height: 140, width: double.infinity),
            const VGap(AppSpacing.md),
          ],
          const AppSkeleton(height: 18, width: 180),
          const VGap(AppSpacing.sm),
          const AppSkeleton(height: 14, width: double.infinity),
          const VGap(AppSpacing.xs),
          const AppSkeleton(height: 14, width: 220),
        ],
      ),
    );
  }
}

class ListSkeleton extends StatelessWidget {
  const ListSkeleton({
    super.key,
    this.itemCount = 5,
    this.hasImage = false,
    this.padding,
  });

  final int itemCount;
  final bool hasImage;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: padding ?? const EdgeInsets.all(AppSpacing.gutter),
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: itemCount,
      separatorBuilder: (_, _) => const VGap(AppSpacing.md),
      itemBuilder: (_, _) => CardSkeleton(hasImage: hasImage),
    );
  }
}

class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    this.message,
    this.title,
    this.onRetry,
    this.retryLabel,
    this.icon,
  });
  final String? message;
  final String? title;
  final VoidCallback? onRetry;
  final String? retryLabel;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final t = Translations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null)
              Icon(icon, size: 40, color: theme.colorScheme.destructive),
            if (title != null) ...[
              const SizedBox(height: 12),
              Text(
                title!,
                style: theme.textTheme.h4,
                textAlign: TextAlign.center,
              ),
            ],
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(
                message!,
                style: theme.textTheme.muted,
                textAlign: TextAlign.center,
              ),
            ],
            if (onRetry != null) ...[
              const VGap(AppSpacing.md),
              AppButton(
                isOutlined: true,
                onPressed: onRetry,
                child: Text(retryLabel ?? t.common.retry),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
