import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/theme/index.dart';
import 'app_spacing.dart';

/// A labeled select field used across Autivo forms and settings.
class LabeledSelect<T> extends StatelessWidget {
  const LabeledSelect({
    required this.value,
    required this.items,
    required this.onChanged,
    super.key,
    this.label,
    this.placeholder,
    this.enabled = true,
    this.minWidth,
    this.maxWidth,
  });

  final String? label;
  final T? value;
  final List<(T, String)> items;
  final ValueChanged<T> onChanged;
  final String? placeholder;
  final bool enabled;
  final double? minWidth;
  final double? maxWidth;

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

    final select = ShadSelect<T>(
      initialValue: safe,
      enabled: enabled && items.isNotEmpty,
      // ShadSelect defaults to a 128px minimum, which produces non-normalized
      // width constraints inside narrow parents. Default to 0 so the field
      // follows its parent's constraints unless a caller opts into a minimum.
      minWidth: minWidth ?? 0,
      maxWidth: maxWidth,
      placeholder: placeholder == null ? null : Text(placeholder!),
      options: [
        for (final item in items) ShadOption<T>(value: item.$1, child: Text(item.$2)),
      ],
      selectedOptionBuilder: (context, value) {
        final match = items.where((e) => e.$1 == value).toList();
        return Text(match.isEmpty ? (placeholder ?? '') : match.first.$2);
      },
      onChanged: (next) {
        if (next != null) onChanged(next);
      },
      decoration: ShadDecoration(
        border: ShadBorder.all(color: scheme.border, radius: BorderRadius.circular(AppRadius.sm)),
        focusedBorder: ShadBorder.all(color: scheme.ring, width: 1.5, radius: BorderRadius.circular(AppRadius.sm)),
      ),
    );

    if (label == null) return select;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label!, style: tt.small.copyWith(fontWeight: FontWeight.w600, color: scheme.foreground)),
        const VGap(AppSpacing.xs),
        select,
      ],
    );
  }
}
