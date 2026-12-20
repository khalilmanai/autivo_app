import 'package:flutter/services.dart' show HapticFeedback, SystemMouseCursors;
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/theme/index.dart';

class CurvedNavigationBar extends StatelessWidget {
  const CurvedNavigationBar({
    required this.destinations,
    required this.currentIndex,
    required this.onTap,
    this.showShadow = true,
    super.key,
  });

  final List<CurvedNavigationDestination> destinations;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    final tt = theme.textTheme;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= AppBreakpoint.compact;

    final bar = Container(
      decoration: BoxDecoration(
        color: isWide ? scheme.card : scheme.background,
        borderRadius: isWide ? BorderRadius.circular(AppRadius.card) : null,
        border: isWide
            ? Border.all(color: scheme.border)
            : Border(
                top: BorderSide(
                  color: scheme.border.withValues(alpha: showShadow ? 0.75 : 0.45),
                ),
              ),
        boxShadow: isWide && showShadow
            ? AppElevation.floatingFor(theme.brightness)
            : null,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xs,
      ),
      child: SizedBox(
        height: AppSpacing.tabBarHeight + AppSpacing.xxs,
        child: Row(
          children: [
            for (var i = 0; i < destinations.length; i++)
              Expanded(
                child: _NavItem(
                  destination: destinations[i],
                  selected: i == currentIndex,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onTap(i);
                  },
                  activeColor: scheme.primary,
                  inactiveColor: scheme.mutedForeground,
                  style: tt.small,
                ),
              ),
          ],
        ),
      ),
    );

    if (!isWide) return bar;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: bar,
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.destination,
    required this.selected,
    required this.onTap,
    required this.activeColor,
    required this.inactiveColor,
    required this.style,
  });

  final CurvedNavigationDestination destination;
  final bool selected;
  final VoidCallback onTap;
  final Color activeColor;
  final Color inactiveColor;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final color = selected ? activeColor : inactiveColor;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Semantics(
          selected: selected,
          button: true,
          label: destination.label,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: AppMotion.fast,
                curve: AppMotion.enter,
                padding: EdgeInsets.symmetric(
                  horizontal: selected ? AppSpacing.md : AppSpacing.sm,
                  vertical: AppSpacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: selected
                      ? activeColor.withValues(alpha: 0.14)
                      : const Color(0x00000000),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: AnimatedScale(
                  scale: selected ? 1.05 : 1.0,
                  duration: AppMotion.fast,
                  curve: AppMotion.enter,
                  child: IconTheme.merge(
                    data: IconThemeData(color: color, size: AppIconSize.md),
                    child: DefaultTextStyle.merge(
                      style: TextStyle(color: color),
                      child: selected
                          ? (destination.selectedIcon ?? destination.icon)
                          : destination.icon,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                destination.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: style.copyWith(
                  color: color,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  fontSize: AppTextScale.muted,
                  letterSpacing: selected ? -0.1 : 0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CurvedNavigationDestination {
  const CurvedNavigationDestination({
    required this.icon,
    required this.label,
    this.selectedIcon,
  });

  final Widget icon;
  final Widget? selectedIcon;
  final String label;
}
