import 'package:flutter/services.dart' show TextInputAction, TextInputFormatter;
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/theme/index.dart';
import 'app_button.dart';

/// A consistent, theme-driven text field for Autivo.
///
/// Includes label, placeholder, validation, prefix/suffix icons, password
/// toggle, and border styling driven by the active [ShadTheme].
class AppTextField extends StatefulWidget {
  const AppTextField({
    required this.label,
    super.key,
    this.hint,
    this.keyboardType,
    this.validator,
    this.controller,
    this.obscureText = false,
    this.readOnly = false,
    this.suffixIcon,
    this.prefixIcon,
    this.icon,
    this.maxLines,
    this.minLines,
    this.contentPadding,
    this.borderRadius,
    this.borderWidth,
    this.fillColor,
    this.focusedBorderColor,
    this.errorBorderColor,
    this.focusedErrorBorderColor,
    this.enabledBorderColor,
    this.onSaved,
    this.textInputAction,
    this.onFieldSubmitted,
    this.onSubmitted,
    this.autofocus = false,
    this.initialValue,
    this.enabled = true,
    this.focusNode,
    this.autofillHints,
    this.inputFormatters,
    this.onChanged,
    this.showLabel = true,
  });

  final String label;
  final String? hint;
  final TextInputType? keyboardType;
  final FormFieldValidator<String>? validator;
  final TextEditingController? controller;
  final bool obscureText;
  final bool readOnly;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final Widget? icon;
  final int? maxLines;
  final int? minLines;
  final EdgeInsetsGeometry? contentPadding;
  final double? borderRadius;
  final double? borderWidth;
  final Color? fillColor;
  final Color? focusedBorderColor;
  final Color? errorBorderColor;
  final Color? focusedErrorBorderColor;
  final Color? enabledBorderColor;
  final FormFieldSetter<String>? onSaved;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;
  final String? initialValue;
  final bool enabled;
  final FocusNode? focusNode;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;

  /// Whether to render the visible label above the field. Set to false when
  /// the field uses a placeholder as its only label (e.g. chat composer).
  final bool showLabel;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscured;
  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    _obscured = widget.obscureText;
  }

  @override
  void didUpdateWidget(covariant AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.obscureText != widget.obscureText) {
      _obscured = widget.obscureText;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    final isPassword = widget.obscureText;
    final maxLines = isPassword ? 1 : (widget.maxLines ?? 1);
    final borderColor = _hasFocus
        ? widget.focusedBorderColor ?? scheme.ring
        : widget.enabledBorderColor ?? scheme.border;
    final radius = BorderRadius.circular(widget.borderRadius ?? AppRadius.input);
    final trailing =
        widget.suffixIcon ??
        (isPassword
            ? AppButton(
                isText: true,
                width: AppSpacing.huge,
                height: AppSpacing.huge,
                onPressed: () => setState(() => _obscured = !_obscured),
                child: Icon(
                  _obscured ? LucideIcons.eye : LucideIcons.eyeOff,
                  size: AppIconSize.sm,
                  color: scheme.mutedForeground,
                ),
              )
            : null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.showLabel) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Text(
              widget.label,
              style: theme.textTheme.small.copyWith(
                fontWeight: FontWeight.w600,
                color: scheme.foreground,
              ),
            ),
          ),
        ],
        Focus(
          onFocusChange: (focused) {
            if (_hasFocus != focused) setState(() => _hasFocus = focused);
          },
          child: AnimatedContainer(
            duration: AppMotion.instant,
            curve: AppMotion.enter,
            decoration: BoxDecoration(
              color: widget.fillColor ?? scheme.card,
              borderRadius: radius,
              border: Border.all(
                color: borderColor,
                width: _hasFocus ? (widget.borderWidth ?? 1.5) : (widget.borderWidth ?? 1),
              ),
              boxShadow: _hasFocus
                  ? [
                      BoxShadow(
                        color: (widget.focusedBorderColor ?? scheme.ring).withValues(alpha: 0.16),
                        blurRadius: 8,
                        spreadRadius: 0,
                      ),
                    ]
                  : null,
            ),
            child: Row(
              crossAxisAlignment: maxLines > 1 ? CrossAxisAlignment.start : CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: ShadInputFormField(
                    id: widget.label,
                    controller: widget.controller,
                    initialValue: widget.controller == null ? widget.initialValue : null,
                    placeholder: widget.hint == null ? null : Text(widget.hint!),
                    keyboardType: widget.keyboardType,
                    validator: widget.validator,
                    obscureText: _obscured,
                    readOnly: widget.readOnly,
                    enabled: widget.enabled,
                    autofocus: widget.autofocus,
                    focusNode: widget.focusNode,
                    leading: widget.prefixIcon ?? widget.icon,
                    maxLines: maxLines,
                    minLines: widget.minLines,
                    padding: widget.contentPadding ??
                        const EdgeInsets.symmetric(
                          horizontal: AppSpacing.inputHorizontalPadding,
                          vertical: AppSpacing.inputVerticalPadding,
                        ),
                    textInputAction: widget.textInputAction,
                    onSubmitted: widget.onSubmitted ?? widget.onFieldSubmitted,
                    autofillHints: widget.autofillHints,
                    onSaved: widget.onSaved,
                    inputFormatters: widget.inputFormatters,
                    onChanged: widget.onChanged,
                    decoration: const ShadDecoration(
                      border: ShadBorder.none,
                      focusedBorder: ShadBorder.none,
                      errorBorder: ShadBorder.none,
                      secondaryBorder: ShadBorder.none,
                      secondaryFocusedBorder: ShadBorder.none,
                      secondaryErrorBorder: ShadBorder.none,
                    ),
                  ),
                ),
                if (trailing != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs, top: AppSpacing.xxs),
                    child: trailing,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
