import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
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
    try {
      final start = DateTime.now();
      final loggedIn = await authVM.tryAutoLogin();
      final elapsed = DateTime.now().difference(start);
      const minimumSplash = Duration(milliseconds: 1600);
      if (elapsed < minimumSplash) {
        await Future.delayed(minimumSplash - elapsed);
      }
      if (!mounted) return;
      if (loggedIn) {
        context.go('/');
      } else if (PrefsService.isFirstLaunch()) {
        context.go('/onboarding');
      } else {
        context.go('/login');
      }
    } catch (_) {
      if (mounted) context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;

    return ColoredBox(
      color: scheme.background,
      child: CurvedBackground(
        enableAnimation: false,
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Hero(
                  tag: 'app_logo',
                  child: const AppLogo(size: 112, iconSize: 48),
                ).animate().fadeIn(duration: 320.ms).scale(begin: const Offset(.92, .92), end: const Offset(1, 1), curve: AppMotion.enter),
                const VGap(AppSpacing.xl),
                Text(
                  t.common.appTitle,
                  style: tt.h1.copyWith(fontWeight: FontWeight.w800, letterSpacing: -1.5),
                ).animate(delay: 80.ms).fadeIn(duration: 280.ms).slideY(begin: .12, end: 0),
                const VGap(AppSpacing.sm),
                Text(
                  t.profile.appDescription.toUpperCase(),
                  style: tt.small.copyWith(color: scheme.primary, fontWeight: FontWeight.w800, letterSpacing: 2),
                  textAlign: TextAlign.center,
                ).animate(delay: 140.ms).fadeIn(duration: 280.ms),
                const VGap(AppSpacing.huge),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: Border.all(color: scheme.border),
                    color: scheme.card.withValues(alpha: .7),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      HugeIcon(icon: HugeIcons.strokeRoundedWifi01, size: AppIconSize.sm, color: scheme.accentForeground),
                      const HGap(AppSpacing.xs),
                      Text(t.common.connected, style: tt.small.copyWith(fontWeight: FontWeight.w700)),
                    ],
                  ),
                ).animate(delay: 220.ms).fadeIn(duration: 260.ms),
                const VGap(AppSpacing.md),
                const AppLoader(size: 28).animate(delay: 260.ms).fadeIn(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
