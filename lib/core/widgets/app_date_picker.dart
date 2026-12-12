import 'package:flutter/cupertino.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/theme/index.dart';
import '../../l10n/translations/strings.g.dart';

Future<DateTime?> showAppDatePicker({
  required BuildContext context,
  DateTime? initialDate,
  DateTime? firstDate,
  DateTime? lastDate,
}) {
  final minimum = firstDate ?? DateTime(1900);
  final maximum = lastDate ?? DateTime(2100);
  final candidate = initialDate ?? DateTime.now();
  var selectedDate = candidate.isBefore(minimum)
      ? minimum
      : candidate.isAfter(maximum)
      ? maximum
      : candidate;
  final translations = Translations.of(context);
  final scheme = ShadTheme.of(context).colorScheme;

  return showCupertinoModalPopup<DateTime>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => SafeArea(
        top: false,
        child: Container(
          decoration: BoxDecoration(
            color: scheme.card,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.lg),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                child: Row(
                  children: [
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(translations.common.cancel),
                    ),
                    Expanded(
                      child: Text(
                        translations.common.selectDate,
                        textAlign: TextAlign.center,
                        style: CupertinoTheme.of(context)
                            .textTheme
                            .navTitleTextStyle
                            .copyWith(color: scheme.foreground),
                      ),
                    ),
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => Navigator.of(context).pop(selectedDate),
                      child: Text(translations.common.done),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: AppSpacing.datePickerHeight,
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: selectedDate,
                  minimumDate: minimum,
                  maximumDate: maximum,
                  onDateTimeChanged: (date) {
                    setState(() => selectedDate = date);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
