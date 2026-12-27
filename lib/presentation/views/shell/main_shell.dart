import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../app/theme/index.dart';
import '../../../core/widgets/curved_navigation_bar.dart';
import '../../../l10n/translations/strings.g.dart';

/// The five top-level destinations, in nav-bar order.
enum ShellTab {
  garage('/garage'),
  services('/services'),
  health('/health'),
  marketplace('/marketplace'),
  profile('/profile');

  const ShellTab(this.location);

  final String location;
}

/// Hosts the persistent bottom navigation bar around the active tab's content.
class MainShell extends StatelessWidget {
  const MainShell({required this.child, required this.location, super.key});

  final Widget child;

  /// The active route location, passed in by the `ShellRoute` builder so the
  /// selected tab is derived from routing state rather than from a duplicated
  /// local field that can drift out of sync.
  final String location;

  static ShellTab _tabFor(String location) {
    if (location.startsWith('/services')) return ShellTab.services;
    if (location.startsWith('/health')) return ShellTab.health;
    if (location.startsWith('/marketplace')) return ShellTab.marketplace;
    if (location.startsWith('/profile')) return ShellTab.profile;
    return ShellTab.garage;
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final active = _tabFor(location);
    final bg = ShadTheme.of(context).colorScheme.background;

    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.hasBoundedHeight
            ? constraints.maxHeight
            : MediaQuery.sizeOf(context).height;

        return SizedBox(
          height: height,
          child: ColoredBox(
            color: bg,
            child: Column(
              children: [
                Expanded(child: child),
                SafeArea(
                  top: false,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppBreakpoint.navMaxWidth,
                      ),
                      child: CurvedNavigationBar(
                        currentIndex: active.index,
                        onTap: (index) {
                          final target = ShellTab.values[index];
                          if (target != active) context.go(target.location);
                        },
                        destinations: [
                          CurvedNavigationDestination(
                            icon: const HugeIcon(
                              icon: HugeIcons.strokeRoundedCar01,
                            ),
                            selectedIcon: const HugeIcon(
                              icon: HugeIcons.strokeRoundedCar01,
                            ),
                            label: t.garage.garage,
                          ),
                          CurvedNavigationDestination(
                            icon: const HugeIcon(
                              icon: HugeIcons.strokeRoundedWrench01,
                            ),
                            selectedIcon: const HugeIcon(
                              icon: HugeIcons.strokeRoundedWrench01,
                            ),
                            label: t.services.services,
                          ),
                          CurvedNavigationDestination(
                            icon: const HugeIcon(
                              icon: HugeIcons.strokeRoundedHealth,
                            ),
                            selectedIcon: const HugeIcon(
                              icon: HugeIcons.strokeRoundedHealth,
                            ),
                            label: t.common.health,
                          ),
                          CurvedNavigationDestination(
                            icon: const HugeIcon(
                              icon: HugeIcons.strokeRoundedStore01,
                            ),
                            selectedIcon: const HugeIcon(
                              icon: HugeIcons.strokeRoundedStore01,
                            ),
                            label: t.marketplace.marketplace,
                          ),
                          CurvedNavigationDestination(
                            icon: const HugeIcon(
                              icon: HugeIcons.strokeRoundedUser,
                            ),
                            selectedIcon: const HugeIcon(
                              icon: HugeIcons.strokeRoundedUser,
                            ),
                            label: t.profile.profile,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
