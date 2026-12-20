import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/theme/index.dart';
import 'app_card.dart';

class MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final Widget? icon;
  final String? caption;
  final Color? accent;

  const MetricTile({
    required this.label,
    required this.value,
    super.key,
    this.icon,
    this.caption,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;
    final a = accent ?? scheme.primary;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: a.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: a.withValues(alpha: .18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null)
            IconTheme(
              data: IconThemeData(color: a, size: AppIconSize.sm),
              child: icon!,
            ),
          if (icon != null) const SizedBox(height: AppSpacing.xs),
          Text(
            value,
            style: tabularStyle(
              tt.large.copyWith(fontWeight: FontWeight.w800),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            label,
            style: tt.small.copyWith(color: scheme.mutedForeground),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (caption != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(caption!, style: tt.muted),
          ],
        ],
      ),
    );
  }
}

class ProgressMeter extends StatelessWidget {
  final String label;
  final double value;
  final Color? color;
  const ProgressMeter({
    required this.label,
    required this.value,
    super.key,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final tt = ShadTheme.of(context).textTheme;
    final scheme = ShadTheme.of(context).colorScheme;
    final v = value.clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: tt.small.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              '${(v * 100).round()}%',
              style: tabularStyle(
                tt.small.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        ShadProgress(
          value: v,
          minHeight: AppSpacing.xs,
          color: color ?? scheme.primary,
        ),
      ],
    );
  }
}

/// A crisp circular radial gauge wrapped in [RepaintBoundary] for 60fps rendering.
class CircularScoreGauge extends StatelessWidget {
  const CircularScoreGauge({
    required this.score,
    required this.color,
    super.key,
    this.size = 76,
    this.strokeWidth = 7,
    this.label,
  });

  /// Percentage value from 0 to 100.
  final int score;
  final Color color;
  final double size;
  final double strokeWidth;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final tt = ShadTheme.of(context).textTheme;
    final clamped = score.clamp(0, 100);
    return RepaintBoundary(
      child: SizedBox(
        width: size,
        height: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: clamped / 100),
          duration: AppMotion.slow,
          curve: AppMotion.enter,
          builder: (context, progress, child) {
            return CustomPaint(
              painter: _CircularGaugePainter(
                progress: progress,
                color: color,
                trackColor: color.withValues(alpha: 0.14),
                strokeWidth: strokeWidth,
              ),
              child: child,
            );
          },
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$clamped%',
                  style: tabularStyle(
                    tt.large.copyWith(
                      fontSize: size * 0.24,
                      fontWeight: FontWeight.w800,
                      color: color,
                      height: 1,
                    ),
                  ),
                ),
                if (label != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    label!,
                    style: tt.muted.copyWith(
                      fontSize: AppTextScale.caption,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CircularGaugePainter extends CustomPainter {
  const _CircularGaugePainter({
    required this.progress,
    required this.color,
    required this.trackColor,
    required this.strokeWidth,
  });

  final double progress;
  final Color color;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(strokeWidth / 2);
    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = trackColor;
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = color;

    canvas.drawArc(rect, 0, math.pi * 2, false, trackPaint);
    if (progress > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * progress.clamp(0.0, 1.0),
        false,
        arcPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CircularGaugePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.strokeWidth != strokeWidth;
}

class IconBadge extends StatelessWidget {
  final IconData? icon;
  final Widget? iconWidget;
  final double size;
  final double? iconSize;
  final Color? color;

  const IconBadge({
    super.key,
    this.icon,
    this.iconWidget,
    this.size = AppIconSize.hero,
    this.iconSize,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    final c = color ?? scheme.primary;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: c.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(color: c.withValues(alpha: .16)),
      ),
      child: Center(
        child: iconWidget ??
            (icon != null
                ? Icon(icon, size: iconSize ?? size * 0.48, color: c)
                : null),
      ),
    );
  }
}

class PageHeader extends StatelessWidget {
  final String title;
  final String? eyebrow;
  final String? subtitle;
  final List<Widget> actions;
  final EdgeInsetsGeometry padding;
  const PageHeader({
    required this.title,
    super.key,
    this.eyebrow,
    this.subtitle,
    this.actions = const [],
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    final tt = ShadTheme.of(context).textTheme;
    final scheme = ShadTheme.of(context).colorScheme;
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (eyebrow != null)
            Text(
              eyebrow!.toUpperCase(),
              style: tt.muted.copyWith(
                fontSize: AppTextScale.muted,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.1,
                color: scheme.primary,
              ),
            ),
          if (eyebrow != null) const SizedBox(height: AppSpacing.xxs),
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: tt.h3.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              ...actions,
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(subtitle!, style: tt.muted),
          ],
        ],
      ),
    );
  }
}

class StatusPill extends StatelessWidget {
  final String label;
  final Color? color;
  final IconData? icon;
  final Widget? iconWidget;
  const StatusPill({
    required this.label,
    super.key,
    this.color,
    this.icon,
    this.iconWidget,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? ShadTheme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: c.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: c.withValues(alpha: .22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (iconWidget != null) ...[
            IconTheme(
              data: IconThemeData(color: c, size: AppIconSize.sm),
              child: iconWidget!,
            ),
            const SizedBox(width: AppSpacing.xxs),
          ] else if (icon != null) ...[
            Icon(icon, size: AppIconSize.sm, color: c),
            const SizedBox(width: AppSpacing.xxs),
          ],
          Text(
            label,
            style: TextStyle(
              color: c,
              fontSize: AppTextScale.small,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  final String status;
  const StatusBadge({required this.status, super.key});
  @override
  Widget build(BuildContext context) {
    return ShadBadge.outline(child: Text(status));
  }
}

class InfoRow extends StatelessWidget {
  final IconData? icon;
  final String label;
  final String value;
  const InfoRow({
    required this.label,
    required this.value,
    super.key,
    this.icon,
  });
  @override
  Widget build(BuildContext context) {
    final tt = ShadTheme.of(context).textTheme;
    final scheme = ShadTheme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: AppIconSize.sm, color: scheme.mutedForeground),
            const SizedBox(width: AppSpacing.xs),
          ],
          Expanded(child: Text(label, style: tt.muted)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: tabularStyle(
                tt.small.copyWith(fontWeight: FontWeight.w600),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// An inset grouped container that places hairline dividers between [children].
class GroupedCard extends StatelessWidget {
  const GroupedCard({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Container(
                height: 1,
                margin: const EdgeInsetsDirectional.only(start: AppSpacing.md),
                color: scheme.border.withValues(alpha: 0.7),
              ),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// A tactile row inside a [GroupedCard] with icon badge, label, optional
/// subtitle/trailing value, and chevron.
class GroupedRowTile extends StatelessWidget {
  const GroupedRowTile({
    required this.title,
    super.key,
    this.subtitle,
    this.icon,
    this.iconWidget,
    this.iconColor,
    this.trailingValue,
    this.trailing,
    this.onTap,
    this.destructive = false,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? iconWidget;
  final Color? iconColor;
  final String? trailingValue;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;
    final tone = destructive ? scheme.destructive : (iconColor ?? scheme.primary);
    final titleColor = destructive ? scheme.destructive : scheme.foreground;

    final row = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + 2,
      ),
      child: Row(
        children: [
          if (icon != null || iconWidget != null) ...[
            IconBadge(
              size: 38,
              color: tone,
              icon: icon,
              iconWidget: iconWidget != null
                  ? IconTheme(
                      data: IconThemeData(color: tone, size: AppIconSize.md),
                      child: iconWidget!,
                    )
                  : null,
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: tt.small.copyWith(
                    fontWeight: FontWeight.w700,
                    color: titleColor,
                  ),
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: tt.muted.copyWith(fontSize: AppTextScale.small),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          if (trailingValue != null) ...[
            const SizedBox(width: AppSpacing.xs),
            Text(
              trailingValue!,
              style: tt.small.copyWith(
                color: scheme.mutedForeground,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (trailing != null)
            trailing!
          else if (onTap != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: AppSpacing.xs),
              child: HugeIcon(
                icon: HugeIcons.strokeRoundedArrowRight01,
                size: AppIconSize.sm,
                color: scheme.mutedForeground,
              ),
            ),
        ],
      ),
    );

    if (onTap == null) return row;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: row,
      ),
    );
  }
}
