import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

Future<DateTime?> showAppDatePicker({
  required BuildContext context,
  DateTime? initialDate,
  DateTime? firstDate,
  DateTime? lastDate,
}) async {
  final now = DateTime.now();
  final initial = initialDate ?? now;
  return showShadDialog<DateTime>(
    context: context,
    builder: (context) => ShadDialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: ShadCalendar(
          initialMonth: DateTime(initial.year, initial.month),
          selected: initial,
          fromMonth: firstDate ?? DateTime(1900),
          toMonth: lastDate ?? DateTime(2100),
          onChanged: (date) {
            if (date == null) return;
            Navigator.of(context).pop(date);
          },
        ),
      ),
    ),
  );
}
