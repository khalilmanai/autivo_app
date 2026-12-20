import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/theme/index.dart';
import 'loading_states.dart';

/// Pull-to-refresh wrapper without Material dependency.
///
/// Uses a [ValueNotifier] for pull progress so overscroll drags never trigger
/// full subtree rebuilds of [child].
class AppRefresh extends StatefulWidget {
  const AppRefresh({required this.onRefresh, required this.child, super.key});

  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  State<AppRefresh> createState() => _AppRefreshState();
}

class _AppRefreshState extends State<AppRefresh> {
  final ValueNotifier<double> _drag = ValueNotifier<double>(0);
  bool _loading = false;

  @override
  void dispose() {
    _drag.dispose();
    super.dispose();
  }

  Future<void> _trigger() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      await widget.onRefresh();
    } finally {
      if (mounted) {
        _drag.value = 0;
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;

    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n is OverscrollNotification && n.overscroll < 0 && !_loading) {
          final next = (_drag.value - n.overscroll).clamp(0.0, 120.0);
          if (next != _drag.value) _drag.value = next;
          if (next > 72) _trigger();
        } else if (n is ScrollEndNotification && !_loading && _drag.value > 0) {
          _drag.value = 0;
        }
        return false;
      },
      child: Stack(
        children: [
          widget.child,
          Positioned(
            top: AppSpacing.xs,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: ValueListenableBuilder<double>(
                valueListenable: _drag,
                builder: (context, drag, _) {
                  final progress = _loading ? 1.0 : (drag / 72).clamp(0.0, 1.0);
                  if (progress <= 0.02) return const SizedBox.shrink();
                  return Opacity(
                    opacity: progress,
                    child: Transform.scale(
                      scale: 0.8 + (progress * 0.2),
                      child: Center(
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: scheme.card,
                            shape: BoxShape.circle,
                            border: Border.all(color: scheme.border),
                            boxShadow: AppElevation.cardFor(theme.brightness),
                          ),
                          child: Center(
                            child: _loading
                                ? AppLoader(size: 16, color: scheme.primary)
                                : Icon(
                                    LucideIcons.arrowDown,
                                    size: AppIconSize.sm,
                                    color: scheme.primary,
                                  ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
