import 'package:flutter/cupertino.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/theme/index.dart';
import 'app_button.dart';

class AppSearchField extends StatefulWidget {
  const AppSearchField({
    required this.hint,
    required this.onChanged,
    super.key,
    this.controller,
    this.onSubmitted,
    this.clearTooltip,
    this.autofocus = false,
    this.enabled = true,
  });

  final String hint;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextEditingController? controller;
  final String? clearTooltip;
  final bool autofocus;
  final bool enabled;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  late final TextEditingController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? TextEditingController();
    _controller.addListener(_onChanged);
  }

  @override
  void didUpdateWidget(covariant AppSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_onChanged);
      if (_ownsController) _controller.dispose();
      // Re-init simple case: not expected in current app.
    }
  }

  void _onChanged() => setState(() {});

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    final theme = CupertinoTheme.of(context);
    return CupertinoTextField(
      controller: _controller,
      placeholder: widget.hint,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      decoration: BoxDecoration(
        color: scheme.card,
        border: Border.all(color: scheme.border),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      style: theme.textTheme.textStyle.copyWith(color: scheme.foreground),
      placeholderStyle: theme.textTheme.textStyle.copyWith(
        color: scheme.mutedForeground,
      ),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      cursorColor: scheme.primary,
      prefix: Padding(
        padding: const EdgeInsetsDirectional.only(
          start: AppSpacing.sm,
          end: AppSpacing.xs,
        ),
        child: HugeIcon(
          icon: HugeIcons.strokeRoundedSearch01,
          size: AppIconSize.sm,
          color: scheme.mutedForeground,
        ),
      ),
      suffix: _controller.text.isEmpty
          ? null
          : Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
              child: Semantics(
                label: widget.clearTooltip ?? 'Clear search',
                button: true,
                child: AppButton(
                  isText: true,
                  width: 36,
                  height: 36,
                  onPressed: () {
                    _controller.clear();
                    widget.onChanged('');
                  },
                  child: HugeIcon(
                    icon: HugeIcons.strokeRoundedCancelCircle,
                    size: AppIconSize.sm,
                    color: scheme.mutedForeground,
                  ),
                ),
              ),
            ),
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
    );
  }
}
