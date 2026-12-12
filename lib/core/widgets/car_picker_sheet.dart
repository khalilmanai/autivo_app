import 'package:flutter/cupertino.dart';

import '../../app/theme/index.dart';
import 'app_bottom_sheet.dart';
import 'app_button.dart';
import 'app_spacing.dart';

/// Shows a bottom sheet listing vehicles to pick from.
///
/// Shared by the maintenance and health screens (previously duplicated).
/// Kept decoupled from models/viewmodels: callers pass `(id, label)` records.
Future<void> showCarPickerSheet({
  required BuildContext context,
  required String title,
  required List<(String, String)> vehicles,
  required ValueChanged<String> onSelected,
}) {
  return AppBottomSheet.show<void>(
    context: context,
    title: Text(title),
    isScrollControlled: true,
    child: Builder(
      builder: (sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final vehicle in vehicles) ...[
            AppButton(
              isText: true,
              width: double.infinity,
              onPressed: () {
                Navigator.pop(sheetContext);
                onSelected(vehicle.$1);
              },
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(vehicle.$2),
              ),
            ),
            const VGap(AppSpacing.xxs),
          ],
        ],
      ),
    ),
  );
}
