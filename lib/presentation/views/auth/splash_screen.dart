import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../app/theme/index.dart';
import '../../../core/storage/prefs_service.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/app_spacing.dart';
import '../../../core/widgets/curved_background.dart';
import '../../../core/widgets/loading_states.dart';
import '../../../l10n/translations/strings.g.dart';
import '../../viewmodels/auth_viewmodel.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    final authVM = context.read<AuthViewModel>();
    final start = DateTime.now();
    bool loggedIn = false;
    try {
      loggedIn = await authVM.tryAutoLogin();
    } catch (_) {
      // Offline-safe: if a local session exists, keep it.
      loggedIn = authVM.isAuthenticated;
    }

    final elapsed = DateTime.now().difference(start);
    const minimumSplash = Duration(milliseconds: 1200);
    if (elapsed < minimumSplash) {
      await Future.delayed(minimumSplash - elapsed);
    }
    if (!mounted) return;

    if (loggedIn || authVM.isAuthenticated) {
      context.go('/garage');
      return;
    }
    if (PrefsService.isFirstLaunch()) {
      context.go('/onboarding');
    } else {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    Widget content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Hero(tag: 'app_logo', child: AppLogo(size: 100)),
          const VGap(AppSpacing.xl),
          Text(
            t.common.appTitle,
            style: tt.h1.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -1.4,
            ),
          ),
          const VGap(AppSpacing.xs),
          Text(
            t.profile.appDescription,
            style: tt.muted.copyWith(
              color: scheme.mutedForeground,
              fontSize: AppTextScale.base,
            ),
            textAlign: TextAlign.center,
          ),
          const VGap(AppSpacing.xxl),
          const AppLoader(size: 24),
        ],
      ),
    );

    if (!reduceMotion) {
      content = content
          .animate()
          .fadeIn(duration: AppMotion.normal, curve: AppMotion.enter)
          .scale(
            begin: const Offset(.95, .95),
            end: const Offset(1, 1),
            duration: AppMotion.normal,
            curve: AppMotion.enter,
          );
    }

    return ColoredBox(
      color: scheme.background,
      child: CurvedBackground(
        enableAnimation: false,
        child: SafeArea(child: Center(child: content)),
      ),
    );
  }
}
