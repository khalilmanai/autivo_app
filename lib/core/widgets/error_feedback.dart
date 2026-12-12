import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../l10n/translations/strings.g.dart';
import '../network/api_exception.dart';
import '../utils/api_error_localizer.dart';
import 'app_spacing.dart';

class ErrorFeedback extends StatelessWidget {
  const ErrorFeedback({super.key, this.error, this.errorObject});
  final Object? error;
  final Object? errorObject;

  @override
  Widget build(BuildContext context) {
    final raw = error ?? errorObject;
    final msg = raw is ApiException
        ? localizeApiException(raw, Translations.of(context))
        : raw?.toString();
    if (msg == null || msg.isEmpty) return const SizedBox.shrink();
    final scheme = ShadTheme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: scheme.destructive.withValues(alpha: .1), borderRadius: BorderRadius.circular(12), border: Border.all(color: scheme.destructive.withValues(alpha: .25))),
        child: Row(children: [Icon(LucideIcons.circleAlert, size: 16, color: scheme.destructive), const HGap(8), Expanded(child: Text(msg, style: ShadTheme.of(context).textTheme.small.copyWith(color: scheme.destructive)))]),
      ),
    );
  }
}
