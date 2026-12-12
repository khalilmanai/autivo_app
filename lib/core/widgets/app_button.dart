import 'package:flutter/cupertino.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/theme/index.dart';

/// A consistent, theme-driven button for Autivo.
///
/// Supports primary, secondary, outline, ghost, destructive, and gradient
/// variants. Loading state shows a spinner and disables the press.
class AppButton extends StatelessWidget {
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

  bool get _enabled => onPressed != null && !isLoading;

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;
    final heightVal = height ?? AppSpacing.buttonHeight;
    final radius = borderRadius ?? AppRadius.button;
    final foreground = !_enabled
        ? scheme.mutedForeground
        : isDestructive
        ? scheme.destructiveForeground
        : isOutlined || isText
        ? scheme.primary
        : scheme.primaryForeground;
    final fill =
        color ??
        (isDestructive
            ? scheme.destructive
            : isOutlined || isText || isGradient || gradient != null
            ? null
            : scheme.primary);
    final content = isLoading
        ? CupertinoActivityIndicator(
            color: foreground,
            radius: AppIconSize.sm / 2,
          )
        : child ?? (label != null ? Text(label!) : const SizedBox.shrink());
    final buttonChild = IconTheme.merge(
      data: IconThemeData(color: foreground),
      child: DefaultTextStyle(
        style: tt.small.copyWith(
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
        child: content,
      ),
    );
    final hasGradient = isGradient || gradient != null;

    Widget button = SizedBox(
      width: width,
      height: heightVal,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: hasGradient ? gradient ?? AppGradients.primary : null,
          border: isOutlined
              ? border ?? Border.all(color: scheme.border)
              : border,
          borderRadius: BorderRadius.circular(radius),
        ),
        child: CupertinoButton(
          onPressed: _enabled ? onPressed : null,
          color: hasGradient ? null : fill,
          disabledColor: scheme.muted,
          borderRadius: BorderRadius.circular(radius),
          minimumSize: Size(0, heightVal),
          padding: width != null && isText
              ? EdgeInsets.zero
              : const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
          pressedOpacity: 0.65,
          child: buttonChild,
        ),
      ),
    );

    if (elevation > 0) {
      button = ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Container(
          decoration: BoxDecoration(boxShadow: AppElevation.card),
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
          if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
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
          if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
          Text(label),
        ],
      ),
    );
  }
}
