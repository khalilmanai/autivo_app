import 'package:flutter/cupertino.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/theme/index.dart';
import '../../l10n/translations/strings.g.dart';
import 'app_spacing.dart';

class AppBottomSheet {
  static Future<T?> show<T>({
    required BuildContext context,
    Widget? title,
    Widget? child,
    double maxHeightFraction = 0.9,
    bool isScrollControlled = true,
    bool isDismissible = true,
  }) {
    return showCupertinoModalPopup<T>(
      context: context,
      barrierColor: const Color(0x88000000),
      barrierDismissible: isDismissible,
      builder: (context) {
        final size = MediaQuery.sizeOf(context);
        final scheme = ShadTheme.of(context).colorScheme;
        return SafeArea(
          top: false,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: size.height * maxHeightFraction,
                maxWidth: AppBreakpoint.formMaxWidth,
              ),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: scheme.card,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppRadius.lg),
                  ),
                  border: Border(
                    top: BorderSide(color: scheme.border),
                    left: BorderSide(color: scheme.border),
                    right: BorderSide(color: scheme.border),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.xs,
                    AppSpacing.md,
                    AppSpacing.md,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: AppSpacing.giant - AppSpacing.xs,
                          height: AppSpacing.xxs,
                          margin: const EdgeInsets.only(bottom: AppSpacing.md),
                          decoration: BoxDecoration(
                            color: scheme.border,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                        ),
                      ),
                      if (title != null) ...[
                        Row(
                          children: [
                            Expanded(
                              child: DefaultTextStyle(
                                style: ShadTheme.of(context).textTheme.large
                                    .copyWith(fontWeight: FontWeight.w600),
                                child: title,
                              ),
                            ),
                            CupertinoButton(
                              padding: EdgeInsets.zero,
                              minimumSize: const Size.square(AppSpacing.huge),
                              onPressed: () => Navigator.of(context).pop(),
                              child: Icon(
                                CupertinoIcons.xmark_circle_fill,
                                size: AppIconSize.lg,
                                color: scheme.mutedForeground,
                              ),
                            ),
                          ],
                        ),
                        const VGap(AppSpacing.xs),
                      ],
                      if (isScrollControlled)
                        Flexible(child: SingleChildScrollView(child: child))
                      else
                        ?child,
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class BottomSheetItem extends StatelessWidget {
  const BottomSheetItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
    this.isSelected = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    final color = isDestructive ? scheme.destructive : scheme.foreground;
    return SizedBox(
      width: double.infinity,
      child: CupertinoButton(
        onPressed: onTap,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        minimumSize: const Size(0, AppSpacing.buttonHeight),
        alignment: Alignment.centerLeft,
        child: Row(
          children: [
            Icon(icon, size: AppIconSize.md, color: color),
            const HGap(AppSpacing.sm),
            Expanded(
              child: Text(
                label,
                style: ShadTheme.of(context).textTheme.p.copyWith(color: color),
              ),
            ),
            if (isSelected)
              Icon(
                CupertinoIcons.check_mark,
                size: AppIconSize.sm,
                color: scheme.primary,
              ),
          ],
        ),
      ),
    );
  }
}

class AppConfirmSheet extends StatelessWidget {
  const AppConfirmSheet({
    required this.title,
    required this.message,
    required this.confirmLabel,
    this.cancelLabel,
    this.isDestructive = false,
    super.key,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String? cancelLabel;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: theme.textTheme.large, textAlign: TextAlign.center),
        const VGap(AppSpacing.xs),
        Text(
          message,
          style: theme.textTheme.muted,
          textAlign: TextAlign.center,
        ),
        const VGap(AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: CupertinoButton(
                onPressed: () => Navigator.of(context).pop(false),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                minimumSize: const Size(0, AppSpacing.buttonHeight),
                child: Text(
                  cancelLabel ?? Translations.of(context).common.cancel,
                ),
              ),
            ),
            const HGap(AppSpacing.sm),
            Expanded(
              child: CupertinoButton(
                color: isDestructive
                    ? theme.colorScheme.destructive
                    : theme.colorScheme.primary,
                onPressed: () => Navigator.of(context).pop(true),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                minimumSize: const Size(0, AppSpacing.buttonHeight),
                child: Text(
                  confirmLabel,
                  style: TextStyle(color: theme.colorScheme.primaryForeground),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
