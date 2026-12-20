import 'package:flutter/widgets.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/theme/index.dart';
import 'app_bottom_sheet.dart';
import 'app_card.dart';
import 'app_spacing.dart';
import 'dashboard_widgets.dart';

/// Shows a bottom sheet listing vehicles to pick from.
///
/// Shared by the maintenance and health screens.
Future<void> showCarPickerSheet({
  required BuildContext context,
  required String title,
  required List<(String, String)> vehicles,
  required ValueChanged<String> onSelected,
  String? selectedId,
}) {
  return AppBottomSheet.show<void>(
    context: context,
    title: Text(title),
    isScrollControlled: true,
    child: Builder(
      builder: (sheetContext) {
        final scheme = ShadTheme.of(sheetContext).colorScheme;
        final tt = ShadTheme.of(sheetContext).textTheme;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final vehicle in vehicles) ...[
              Builder(
                builder: (context) {
                  final selected = vehicle.$1 == selectedId;
                  return AppCard(
                    onTap: () {
                      Navigator.pop(sheetContext);
                      onSelected(vehicle.$1);
                    },
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    color: selected
                        ? scheme.primary.withValues(alpha: 0.08)
                        : null,
                    border: selected
                        ? Border.all(color: scheme.primary.withValues(alpha: 0.45))
                        : null,
                    child: Row(
                      children: [
                        IconBadge(
                          size: 38,
                          color: selected ? scheme.primary : scheme.mutedForeground,
                          iconWidget: HugeIcon(
                            icon: HugeIcons.strokeRoundedCar01,
                            size: AppIconSize.md,
                            color: selected ? scheme.primary : scheme.mutedForeground,
                          ),
                        ),
                        const HGap(AppSpacing.sm),
                        Expanded(
                          child: Text(
                            vehicle.$2,
                            style: tt.small.copyWith(
                              fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                              color: selected ? scheme.primary : scheme.foreground,
                            ),
                          ),
                        ),
                        if (selected)
                          HugeIcon(
                            icon: HugeIcons.strokeRoundedTick02,
                            size: AppIconSize.sm,
                            color: scheme.primary,
                          ),
                      ],
                    ),
                  );
                },
              ),
              const VGap(AppSpacing.xs),
            ],
          ],
        );
      },
    ),
  );
}
