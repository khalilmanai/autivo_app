import 'package:flutter/widgets.dart';
import 'package:lottie/lottie.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/theme/racing_theme.dart';
import 'app_spacing.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.title,
    super.key,
    this.subtitle,
    this.message,
    this.lottieAsset,
    this.icon,
    this.action,
    this.onRetry,
    this.retryLabel,
  });

  final String title;
  final String? subtitle;
  final String? message;
  final String? lottieAsset;
  final IconData? icon;
  final Widget? action;
  final VoidCallback? onRetry;
  final String? retryLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (lottieAsset != null)
              SizedBox(width: 200, height: 200, child: Lottie.asset(lottieAsset!))
            else
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: scheme.muted,
                  borderRadius: BorderRadius.circular(AppRadius.hero),
                  border: Border.all(color: scheme.border),
                ),
                child: Icon(icon ?? LucideIcons.inbox, size: 40, color: scheme.mutedForeground),
              ),
            const VGap(AppSpacing.lg),
            Text(title, style: theme.textTheme.large, textAlign: TextAlign.center),
            if (subtitle != null) ...[
              const VGap(AppSpacing.sm),
              Text(subtitle!, style: theme.textTheme.muted, textAlign: TextAlign.center),
            ],
            if (action != null) ...[
              const VGap(AppSpacing.lg),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}