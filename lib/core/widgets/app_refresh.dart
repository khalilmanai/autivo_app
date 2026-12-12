import 'package:flutter/widgets.dart';

import 'package:shadcn_ui/shadcn_ui.dart';

/// Minimal pull-to-refresh without Material dependency.
class AppRefresh extends StatefulWidget {
  const AppRefresh({required this.onRefresh, required this.child, super.key});
  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  State<AppRefresh> createState() => _AppRefreshState();
}

class _AppRefreshState extends State<AppRefresh> {
  bool _loading = false;
  double _drag = 0;

  Future<void> _trigger() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      await widget.onRefresh();
    } finally {
      if (mounted) setState(() { _loading = false; _drag = 0; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n is OverscrollNotification && n.overscroll < 0 && !_loading) {
          _drag = (_drag - n.overscroll).clamp(0, 120);
          setState(() {});
          if (_drag > 72) _trigger();
        }
        if (n is ScrollEndNotification && !_loading) {
          if (_drag > 0) setState(() => _drag = 0);
        }
        return false;
      },
      child: Stack(
        children: [
          widget.child,
          Positioned(
            top: 8,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Opacity(
                opacity: _loading ? 1 : (_drag / 72).clamp(0, 1),
                child: Center(
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(color: scheme.card, shape: BoxShape.circle, border: Border.all(color: scheme.border)),
                    padding: const EdgeInsets.all(6),
                    child: _loading
                        ? SizedBox(width: 18, height: 18, child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: scheme.primary, width: 2))))
                        : Icon(LucideIcons.arrowDown, size: 16, color: scheme.primary),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
