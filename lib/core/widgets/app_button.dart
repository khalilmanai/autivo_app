import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/theme/index.dart';
import 'loading_states.dart';

/// A consistent, theme-driven button for Autivo.
///
/// Supports primary, secondary, outline, ghost, destructive, and gradient
/// variants. Loading state shows a spinner and disables the press.
class AppButton extends StatefulWidget {
  const AppButton({
    required this.onPressed,
    this.child,
    this.label,
    super.key,
    this.isLoading = false,
    this.isDestructive = false,
    this.isOutlined = false,
    this.isText = false,
    this.isGradient = false,
    this.width,
    this.height,
    this.gradient,
    this.enableMicroInteraction = true,
    this.color,
    this.borderRadius,
    this.border,
    this.elevation = 0,
  });

  final VoidCallback? onPressed;
  final Widget? child;
  final String? label;
  final bool isLoading;
  final bool isDestructive;
  final bool isOutlined;
  final bool isText;
  final bool isGradient;
  final double? width;
  final double? height;
  final Gradient? gradient;
  final bool enableMicroInteraction;
  final Color? color;
  final double? borderRadius;
  final Border? border;
  final double elevation;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null && !widget.isLoading;

  void _handleTap() {
    if (!_enabled) return;
    if (widget.enableMicroInteraction) {
      HapticFeedback.selectionClick();
    }
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    final tt = theme.textTheme;
    final heightVal = widget.height ?? AppSpacing.buttonHeight;
    final radius = widget.borderRadius ?? AppRadius.button;
    final foreground = !_enabled
        ? scheme.mutedForeground
        : widget.isDestructive
        ? (widget.isOutlined || widget.isText
            ? scheme.destructive
            : scheme.destructiveForeground)
        : widget.isOutlined || widget.isText
        ? scheme.primary
        : scheme.primaryForeground;
    final fill = widget.color ??
        (widget.isDestructive
            ? (widget.isOutlined || widget.isText
                ? const Color(0x00000000)
                : scheme.destructive)
            : widget.isOutlined ||
                    widget.isText ||
                    widget.isGradient ||
                    widget.gradient != null
                ? const Color(0x00000000)
                : scheme.primary);
    final content = widget.isLoading
        ? AppLoader(size: AppIconSize.sm, color: foreground)
        : widget.child ??
            (widget.label != null ? Text(widget.label!) : const SizedBox.shrink());
    final buttonChild = IconTheme.merge(
      data: IconThemeData(color: foreground, size: AppIconSize.sm),
      child: DefaultTextStyle(
        style: tt.small.copyWith(fontWeight: FontWeight.w600, color: foreground),
        child: content,
      ),
    );
    final hasGradient = widget.isGradient || widget.gradient != null;
    final variant = widget.isDestructive
        ? (widget.isOutlined
            ? ShadButtonVariant.outline
            : widget.isText
                ? ShadButtonVariant.ghost
                : ShadButtonVariant.destructive)
        : widget.isOutlined
            ? ShadButtonVariant.outline
            : widget.isText
                ? ShadButtonVariant.ghost
                : ShadButtonVariant.primary;

    Widget button = SizedBox(
      width: widget.width,
      height: heightVal,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: hasGradient ? null : fill,
          gradient: hasGradient ? (widget.gradient ?? AppGradients.primary) : null,
          border: widget.isOutlined
              ? widget.border ??
                  Border.all(
                    color: widget.isDestructive
                        ? scheme.destructive.withValues(alpha: 0.4)
                        : scheme.border,
                  )
              : widget.border,
          borderRadius: BorderRadius.circular(radius),
          boxShadow: widget.elevation > 0
              ? AppElevation.cardFor(theme.brightness)
              : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: ShadButton.raw(
            variant: variant,
            onPressed: _enabled ? _handleTap : null,
            height: heightVal,
            padding: widget.width != null && widget.isText
                ? EdgeInsets.zero
                : const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
            backgroundColor: const Color(0x00000000),
            hoverBackgroundColor: (widget.isOutlined || widget.isText)
                ? scheme.accent.withValues(alpha: 0.45)
                : scheme.primaryForeground.withValues(alpha: 0.08),
            child: Center(child: buttonChild),
          ),
        ),
      ),
    );

    if (widget.enableMicroInteraction && _enabled) {
      button = Listener(
        onPointerDown: (_) => setState(() => _pressed = true),
        onPointerUp: (_) => setState(() => _pressed = false),
        onPointerCancel: (_) => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 0.975 : 1.0,
          duration: AppMotion.instant,
          curve: AppMotion.enter,
          child: button,
        ),
      );
    }

    return button;
  }
}

/// Convenience primary button with label and optional icon.
class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.isLoading = false,
    this.icon,
    this.width,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final dynamic icon;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return AppButton(
      onPressed: onPressed,
      isLoading: isLoading,
      width: width ?? double.infinity,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18),
            const SizedBox(width: 8),
          ],
          Text(label),
        ],
      ),
    );
  }
}

/// Destructive action button.
class AppDestructiveButton extends StatelessWidget {
  const AppDestructiveButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.isLoading = false,
    this.icon,
    this.width,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final dynamic icon;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return AppButton(
      onPressed: onPressed,
      isLoading: isLoading,
      isDestructive: true,
      width: width ?? double.infinity,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18),
            const SizedBox(width: 8),
          ],
          Text(label),
        ],
      ),
    );
  }
}
