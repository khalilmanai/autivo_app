import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/theme/index.dart';
import 'app_spacing.dart';

/// A consistent, theme-driven card for Autivo.
///
/// Supports solid fill, gradients, borders, brightness-aware shadows, glow,
/// and tactile press feedback when [onTap] is provided.
class AppCard extends StatefulWidget {
  const AppCard({
    required this.child,
    super.key,
    this.padding,
    this.onTap,
    this.color,
    this.gradient,
    this.border,
    this.margin,
    this.radius = AppRadius.md,
    this.showShadow = false,
    this.width,
    this.showGlow = false,
    this.height,
    this.accent,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? color;
  final Gradient? gradient;
  final Border? border;
  final EdgeInsetsGeometry? margin;
  final double radius;
  final bool showShadow;
  final double? width;
  final bool showGlow;
  final double? height;
  final Color? accent;

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    final glowColor = widget.accent ?? scheme.primary;

    Widget card = Container(
      width: widget.width,
      height: widget.height,
      margin: widget.margin,
      decoration: BoxDecoration(
        color: widget.gradient == null ? (widget.color ?? scheme.card) : null,
        gradient: widget.gradient,
        borderRadius: BorderRadius.circular(widget.radius),
        border: widget.border ?? Border.all(color: scheme.border),
        boxShadow: widget.showShadow ? AppElevation.cardFor(theme.brightness) : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.radius),
        child: Padding(
          padding: widget.padding ?? const EdgeInsets.all(AppSpacing.lg),
          child: widget.child,
        ),
      ),
    );

    if (widget.showGlow) {
      card = Stack(
        children: [
          card,
          Positioned.fill(
            child: IgnorePointer(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(widget.radius),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(-0.8, -1),
                      radius: 1.2,
                      colors: [
                        glowColor.withValues(alpha: 0.14),
                        const Color(0x00000000),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (widget.onTap == null) return card;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        behavior: HitTestBehavior.opaque,
        child: AnimatedScale(
          scale: _pressed ? 0.985 : 1.0,
          duration: AppMotion.instant,
          curve: AppMotion.enter,
          child: card,
        ),
      ),
    );
  }
}

/// A stat card with icon, value, label, optional subtitle and trend.
class StatCard extends StatelessWidget {
  const StatCard({
    required this.label,
    required this.value,
    required this.icon,
    this.color,
    this.onTap,
    this.subtitle,
    this.trend,
    super.key,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color? color;
  final VoidCallback? onTap;
  final String? subtitle;
  final String? trend;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    final iconColor = color ?? scheme.primary;
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.button),
              border: Border.all(color: iconColor.withValues(alpha: 0.2)),
            ),
            child: Icon(icon, color: iconColor, size: AppIconSize.lg),
          ),
          const VGap(AppSpacing.md),
          Text(
            value,
            style: tabularStyle(
              theme.textTheme.h3.copyWith(
                fontWeight: FontWeight.w800,
                color: scheme.foreground,
              ),
            ),
          ),
          const VGap(AppSpacing.xxs),
          Text(label, style: theme.textTheme.muted),
          if (subtitle != null) ...[
            const VGap(AppSpacing.xxs),
            Text(
              subtitle!,
              style: theme.textTheme.small.copyWith(
                color: scheme.mutedForeground,
              ),
            ),
          ],
          if (trend != null) ...[
            const VGap(AppSpacing.xs),
            Text(
              trend!,
              style: theme.textTheme.small.copyWith(
                color: iconColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A card with a gradient background.
class GradientCard extends StatelessWidget {
  const GradientCard({
    required this.child,
    this.onTap,
    this.padding,
    this.gradient,
    this.radius,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final Gradient? gradient;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: padding,
      radius: radius ?? AppRadius.md,
      gradient: gradient ?? AppGradients.primary,
      border: Border.all(
        color: ShadTheme.of(
          context,
        ).colorScheme.primary.withValues(alpha: 0.25),
      ),
      child: child,
    );
  }
}

/// A hero card with glow and gradient for featured content.
class HeroCard extends StatelessWidget {
  const HeroCard({
    required this.child,
    this.padding,
    this.gradient,
    this.glowColor,
    this.onTap,
    this.showGlow = true,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Gradient? gradient;
  final Color? glowColor;
  final VoidCallback? onTap;
  final bool showGlow;

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    final glow = glowColor ?? scheme.primary;
    return AppCard(
      onTap: onTap,
      padding: padding ?? const EdgeInsets.all(AppSpacing.xl),
      gradient: gradient ?? AppGradients.glass(scheme),
      border: Border.all(color: glow.withValues(alpha: 0.24)),
      showGlow: showGlow,
      showShadow: true,
      accent: glow,
      child: child,
    );
  }
}

/// A card that displays a progress bar.
class ProgressCard extends StatelessWidget {
  const ProgressCard({
    required this.label,
    required this.value,
    required this.progress,
    this.icon,
    super.key,
  });

  final String label;
  final String value;
  final double progress;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    final p = progress.clamp(0.0, 1.0);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: scheme.primary),
                const HGap(AppSpacing.xs),
              ],
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.small.copyWith(
                    color: scheme.mutedForeground,
                  ),
                ),
              ),
              Text(
                value,
                style: tabularStyle(
                  theme.textTheme.small.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const VGap(AppSpacing.sm),
          ShadProgress(value: p),
        ],
      ),
    );
  }
}

/// A theme-driven badge for status labels.
class AppBadge extends StatelessWidget {
  const AppBadge({
    required this.label,
    this.color,
    this.icon,
    this.compact = false,
    this.radius,
    this.backgroundColor,
    this.outline = false,
    this.destructive = false,
    super.key,
  });

  final String label;
  final Color? color;
  final dynamic icon;
  final bool compact;
  final double? radius;
  final Color? backgroundColor;
  final bool outline;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    final c = color ?? (destructive ? scheme.destructive : scheme.primary);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: outline
            ? const Color(0x00000000)
            : (backgroundColor ?? c.withValues(alpha: 0.12)),
        borderRadius: BorderRadius.circular(radius ?? AppRadius.pill),
        border: Border.all(
          color: outline
              ? (destructive ? scheme.destructive : c.withValues(alpha: 0.28))
              : c.withValues(alpha: 0.24),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: c),
            const HGap(4),
          ],
          Text(
            label,
            style: ShadTheme.of(context).textTheme.small.copyWith(
              color: destructive ? scheme.destructive : c,
              fontSize: compact ? AppTextScale.muted : AppTextScale.small,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
