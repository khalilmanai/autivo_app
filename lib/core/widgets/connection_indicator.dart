import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/theme/index.dart';
import 'app_spacing.dart';

/// Compact live/connecting status indicator for marketplace screens.
class ConnectionIndicator extends StatelessWidget {
  const ConnectionIndicator({
    required this.isLive,
    required this.liveLabel,
    required this.connectingLabel,
    super.key,
  });

  final bool isLive;
  final String liveLabel;
  final String connectingLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    final tt = theme.textTheme;
    final dotColor = isLive
        ? (statusColorsFor(theme.brightness)['active'] ?? scheme.primary)
        : scheme.mutedForeground;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs + 2,
      ),
      decoration: BoxDecoration(
        color: isLive
            ? dotColor.withValues(alpha: 0.12)
            : scheme.muted.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(
          color: isLive
              ? dotColor.withValues(alpha: 0.24)
              : scheme.border.withValues(alpha: 0.55),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const HGap(AppSpacing.xs),
          Text(
            isLive ? liveLabel : connectingLabel,
            style: tt.small.copyWith(
              color: isLive ? dotColor : scheme.mutedForeground,
              fontSize: AppTextScale.caption,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
