import 'package:flutter/cupertino.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/theme/index.dart';
import '../../l10n/translations/strings.g.dart';
import 'app_spacing.dart';

/// A labeled select field used across Autivo forms and settings.
///
/// Replaces the many hand-rolled `_select` / `_selectField` / `_sectionSelect`
/// helpers so every dropdown shares one look and behavior. [label] is optional;
/// when omitted only the select is rendered (useful inside settings tiles).
class LabeledSelect<T> extends StatelessWidget {
  const LabeledSelect({
    required this.value,
    required this.items,
    required this.onChanged,
    super.key,
    this.label,
    this.placeholder,
    this.enabled = true,
  });

  final String? label;
  final T? value;
  final List<(T, String)> items;
  final ValueChanged<T> onChanged;
  final String? placeholder;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final tt = theme.textTheme;
    final scheme = theme.colorScheme;
    final safe = items.any((e) => e.$1 == value)
        ? value
        : placeholder == null && items.isNotEmpty
        ? items.first.$1
        : null;
    final selectedLabel = safe == null
        ? placeholder ?? ''
        : items.firstWhere((e) => e.$1 == safe).$2;

    final select = Container(
      decoration: BoxDecoration(
        color: scheme.card,
        border: Border.all(color: scheme.border),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: CupertinoButton(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        minimumSize: const Size(0, AppSpacing.buttonHeight),
        onPressed: !enabled || items.isEmpty
            ? null
            : () async {
                final selected = await showCupertinoModalPopup<T>(
                  context: context,
                  builder: (sheetContext) => CupertinoActionSheet(
                    title: label == null ? null : Text(label!),
                    actions: [
                      for (final item in items)
                        CupertinoActionSheetAction(
                          isDefaultAction: safe != null && item.$1 == safe,
                          onPressed: () =>
                              Navigator.of(sheetContext).pop<T>(item.$1),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(item.$2),
                              if (safe != null && item.$1 == safe) ...[
                                const HGap(AppSpacing.xs),
                                Icon(
                                  CupertinoIcons.check_mark,
                                  color: scheme.primary,
                                  size: AppIconSize.sm,
                                ),
                              ],
                            ],
                          ),
                        ),
                    ],
                    cancelButton: CupertinoActionSheetAction(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      child: Text(Translations.of(context).common.cancel),
                    ),
                  ),
                );
                if (selected != null) onChanged(selected);
              },
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              fit: FlexFit.loose,
              child: Text(
                selectedLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.start,
                style: tt.small.copyWith(
                  color: safe == null
                      ? scheme.mutedForeground
                      : scheme.foreground,
                ),
              ),
            ),
            const HGap(AppSpacing.xs),
            Icon(
              CupertinoIcons.chevron_down,
              color: scheme.mutedForeground,
              size: AppIconSize.sm,
            ),
          ],
        ),
      ),
    );

    if (label == null) return select;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label!, style: tt.small.copyWith(fontWeight: FontWeight.w600)),
        const VGap(AppSpacing.xs),
        select,
      ],
    );
  }
}
