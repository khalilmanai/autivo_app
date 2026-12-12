import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/theme/index.dart';

/// A consistent page scaffold for Autivo screens.
///
/// Wraps content in a [ColoredBox] with the theme background, a [SafeArea],
/// optional header/footer, and a floating action button. All spacing and
/// colors come from the active [ShadTheme].
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    required this.body,
    super.key,
    this.header,
    this.footer,
    this.floatingActionButton,
    this.backgroundColor,
    this.padding,
    this.title,
    this.actions,
    this.leading,
    this.bottomNavigationBar,
    this.showHeader = true,
    this.maxContentWidth,
  });

  final Widget body;
  final Widget? header;
  final Widget? footer;
  final Widget? floatingActionButton;
  final Color? backgroundColor;
  final EdgeInsetsGeometry? padding;
  final String? title;
  final List<Widget>? actions;
  final Widget? leading;
  final Widget? bottomNavigationBar;
  final bool showHeader;

  /// Caps and centers the body content on large screens. Set to `null` to
  /// disable capping (e.g. for horizontally scrolling content).
  final double? maxContentWidth;

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final cap = maxContentWidth ?? AppBreakpoint.contentMaxWidth;
    Widget content = body;
    if (padding != null) content = Padding(padding: padding!, child: content);
    if (screenWidth > cap) {
      content = Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: cap),
          child: content,
        ),
      );
    }

    Widget? resolvedHeader;
    final trailingWidth = (actions?.length ?? 0) * AppSpacing.huge;
    final titleInset = trailingWidth > AppSpacing.giant
        ? trailingWidth
        : AppSpacing.giant;
    if (showHeader &&
        (header != null ||
            title != null ||
            leading != null ||
            (actions?.isNotEmpty ?? false))) {
      resolvedHeader =
          header ??
          ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                decoration: BoxDecoration(
                  color: (backgroundColor ?? scheme.background).withValues(
                    alpha: 0.94,
                  ),
                  border: Border(
                    bottom: BorderSide(
                      color: scheme.border.withValues(alpha: 0.65),
                    ),
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.gutter,
                  vertical: AppSpacing.xs,
                ),
                child: SizedBox(
                  height: AppSpacing.huge,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (title != null)
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: titleInset),
                          child: Text(
                            title!,
                            style: tt.large.copyWith(
                              fontWeight: FontWeight.w600,
                              color: scheme.foreground,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          leading ?? const SizedBox(width: AppSpacing.giant),
                          if (actions?.isNotEmpty ?? false)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: actions!,
                            )
                          else
                            const SizedBox(width: AppSpacing.giant),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
    }

    return ColoredBox(
      color: backgroundColor ?? scheme.background,
      child: Stack(
        children: [
          SafeArea(
            bottom: footer == null && bottomNavigationBar == null,
            child: Column(
              children: [
                ?resolvedHeader,
                Expanded(child: content),
                footer == null
                    ? const SizedBox.shrink()
                    : SafeArea(top: false, child: footer!),
                bottomNavigationBar == null
                    ? const SizedBox.shrink()
                    : bottomNavigationBar!,
              ],
            ),
          ),
          if (floatingActionButton != null)
            Positioned(
              right: 16,
              bottom: 16 + MediaQuery.viewPaddingOf(context).bottom,
              child: floatingActionButton!,
            ),
        ],
      ),
    );
  }
}

/// A consistent app bar for Autivo screens.
class AppAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AppAppBar({
    super.key,
    this.title,
    this.leading,
    this.actions = const [],
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
  });

  final Widget? title;
  final Widget? leading;
  final List<Widget> actions;
  final EdgeInsetsGeometry padding;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return Padding(
      padding: padding,
      child: SizedBox(
        height: 56,
        child: Row(
          children: [
            if (leading != null) leading! else const SizedBox(width: 4),
            if (title != null)
              Expanded(
                child: DefaultTextStyle(
                  style: theme.textTheme.large.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                  child: title!,
                ),
              )
            else
              const Spacer(),
            ...actions,
          ],
        ),
      ),
    );
  }
}

/// Consistent toast/snackbar notifications.
class AppSnackBar {
  static void show(BuildContext context, Object message, {bool error = false}) {
    final text = switch (message) {
      final String s => s,
      final SnackBar s when s.content is Text => (s.content as Text).data ?? '',
      final SnackBar s => s.content?.toString() ?? '',
      _ => message.toString(),
    };
    final sonner = ShadSonner.maybeOf(context);
    if (sonner != null) {
      sonner.show(
        error
            ? ShadToast.destructive(description: Text(text))
            : ShadToast(description: Text(text)),
      );
      return;
    }
    final toaster = ShadToaster.maybeOf(context);
    if (toaster != null) {
      toaster.show(
        error
            ? ShadToast.destructive(description: Text(text))
            : ShadToast(description: Text(text)),
      );
    }
  }
}

// Backward-compatible type aliases.
class ScaffoldMessenger {
  static AppScaffoldMessenger? maybeOf(BuildContext context) =>
      AppScaffoldMessenger(context);
}

class AppScaffoldMessenger {
  AppScaffoldMessenger(this.context);
  final BuildContext context;
  void showSnackBar(SnackBar snackBar) {
    final sonner = ShadSonner.maybeOf(context);
    final text = snackBar.content;
    if (sonner != null && text != null) {
      sonner.show(ShadToast(description: text));
    }
  }
}

class SnackBar {
  const SnackBar({
    this.content,
    this.duration,
    this.behavior,
    this.action,
    this.backgroundColor,
  });
  final Widget? content;
  final Duration? duration;
  final Object? behavior;
  final Object? action;
  final Color? backgroundColor;
}

class SnackBarBehavior {
  static const floating = Object();
}

class SnackBarAction {
  const SnackBarAction({required this.label, required this.onPressed});
  final String label;
  final VoidCallback onPressed;
}
