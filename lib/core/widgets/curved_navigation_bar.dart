import 'package:flutter/cupertino.dart';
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
    final scheme = ShadTheme.of(context).colorScheme;
    return SizedBox(
      height: AppSpacing.tabBarHeight,
      child: CupertinoTabBar(
        items: [
          for (final destination in destinations)
            BottomNavigationBarItem(
              icon: destination.icon,
              activeIcon: destination.selectedIcon ?? destination.icon,
              label: destination.label,
            ),
        ],
        currentIndex: currentIndex,
        onTap: onTap,
        backgroundColor: scheme.background.withValues(alpha: 0.96),
        activeColor: scheme.primary,
        inactiveColor: scheme.mutedForeground,
        border: Border(
          top: BorderSide(
            color: scheme.border.withValues(alpha: showShadow ? 0.8 : 0.5),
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
