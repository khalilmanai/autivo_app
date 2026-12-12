import 'dart:math' as math;

import 'package:flutter/services.dart' show HapticFeedback, SystemMouseCursors;
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:lottie/lottie.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../app/theme/index.dart';
import '../../../core/storage/prefs_service.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/app_spacing.dart';
import '../../../core/widgets/curved_background.dart';
import '../../../l10n/translations/strings.g.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isFinishing = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    if (_isFinishing) return;
    setState(() => _isFinishing = true);
    await PrefsService.setFirstLaunchDone();
    if (!mounted) return;
    context.go('/login');
  }

  void _goToPage(int page) {
    if (_isFinishing || page == _currentPage) return;
    HapticFeedback.selectionClick();
    _pageController.animateToPage(
      page,
      duration: AppMotion.normal,
      curve: AppMotion.smooth,
    );
  }

  void _handlePrimaryAction(int pageCount) {
    if (_currentPage < pageCount - 1) {
      _goToPage(_currentPage + 1);
    } else {
      HapticFeedback.lightImpact();
      _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final scheme = ShadTheme.of(context).colorScheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final pages = [
      _OnboardingPageData(
        title: t.profile.onboardingGarageTitle,
        subtitle: t.profile.onboardingGarageSubtitle,
        asset: 'assets/lottie/car_animation.json',
        fallbackIcon: HugeIcon(
          icon: HugeIcons.strokeRoundedCar01,
          size: 80,
          color: scheme.primary,
        ),
      ),
      _OnboardingPageData(
        title: t.profile.onboardingMaintenanceTitle,
        subtitle: t.profile.onboardingMaintenanceSubtitle,
        asset: 'assets/lottie/garage_animation.json',
        fallbackIcon: HugeIcon(
          icon: HugeIcons.strokeRoundedDashboardSquare01,
          size: 80,
          color: scheme.primary,
        ),
      ),
      _OnboardingPageData(
        title: t.profile.onboardingHealthTitle,
        subtitle: t.profile.onboardingHealthSubtitle,
        asset: 'assets/lottie/maintenance_animation.json',
        fallbackIcon: HugeIcon(
          icon: HugeIcons.strokeRoundedSettings02,
          size: 80,
          color: scheme.primary,
        ),
      ),
    ];

    final isLastPage = _currentPage == pages.length - 1;

    return ColoredBox(
      color: scheme.background,
      child: CurvedBackground(
        enableAnimation: false,
        child: SafeArea(
          child: Column(
            children: [
              _OnboardingHeader(
                appTitle: t.common.appTitle,
                skipLabel: t.common.skip,
                showSkip: !isLastPage,
                isBusy: _isFinishing,
                reduceMotion: reduceMotion,
                onSkip: _finish,
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (page) => setState(() => _currentPage = page),
                  itemCount: pages.length,
                  itemBuilder: (context, index) => _OnboardingSlide(
                    data: pages[index],
                    isActive: index == _currentPage,
                    reduceMotion: reduceMotion,
                  ),
                ),
              ),
              _OnboardingFooter(
                pageCount: pages.length,
                currentPage: _currentPage,
                primaryLabel: isLastPage ? t.profile.getStarted : t.common.next,
                isFinishing: _isFinishing,
                onSelectPage: _goToPage,
                onPrimaryPressed: () => _handlePrimaryAction(pages.length),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.title,
    required this.subtitle,
    required this.asset,
    required this.fallbackIcon,
  });

  final String title;
  final String subtitle;
  final String asset;
  final Widget fallbackIcon;
}

class _OnboardingHeader extends StatelessWidget {
  const _OnboardingHeader({
    required this.appTitle,
    required this.skipLabel,
    required this.showSkip,
    required this.isBusy,
    required this.reduceMotion,
    required this.onSkip,
  });

  final String appTitle;
  final String skipLabel;
  final bool showSkip;
  final bool isBusy;
  final bool reduceMotion;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;

    final content = Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.sm,
        AppSpacing.gutter,
        0,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: Border.all(color: scheme.border),
              color: scheme.card.withValues(alpha: .7),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Hero(
                  tag: 'app_logo',
                  child: const AppLogo(size: 32, iconSize: 18),
                ),
                const HGap(AppSpacing.xxs),
                Text(
                  appTitle,
                  style: tt.small.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          const Spacer(),
          IgnorePointer(
            ignoring: !showSkip || isBusy,
            child: AnimatedOpacity(
              duration: AppMotion.fast,
              opacity: showSkip ? 1.0 : 0.0,
              child: AppButton(
                isText: true,
                onPressed: showSkip && !isBusy ? onSkip : null,
                child: Text(skipLabel),
              ),
            ),
          ),
        ],
      ),
    );

    return reduceMotion ? content : content.animate().fadeIn(duration: 240.ms);
  }
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({
    required this.data,
    required this.isActive,
    required this.reduceMotion,
  });

  final _OnboardingPageData data;
  final bool isActive;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxFromWidth = constraints.maxWidth * 0.52;
        final maxFromHeight = constraints.maxHeight * 0.42;
        final lottieSize = math
            .min(maxFromWidth, maxFromHeight)
            .clamp(132.0, 260.0);
        final minHeight = (constraints.maxHeight - (AppSpacing.gutter * 2))
            .clamp(0.0, double.infinity);

        final illustration = ExcludeSemantics(
          child: Container(
            width: lottieSize,
            height: lottieSize,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.card.withValues(alpha: .45),
              border: Border.all(color: scheme.border.withValues(alpha: .45)),
            ),
            child: Lottie.asset(
              data.asset,
              fit: BoxFit.contain,
              animate: !reduceMotion && isActive,
              errorBuilder: (_, _, _) => Center(child: data.fallbackIcon),
            ),
          ),
        );

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.gutter,
            vertical: AppSpacing.md,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppBreakpoint.formMaxWidth,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (reduceMotion)
                      illustration
                    else
                      illustration
                          .animate()
                          .fadeIn(duration: 300.ms, curve: Curves.easeOut)
                          .scale(
                            begin: const Offset(.95, .95),
                            end: const Offset(1, 1),
                            duration: 300.ms,
                            curve: Curves.easeOutCubic,
                          ),
                    const VGap(AppSpacing.xl),
                    Semantics(
                      header: true,
                      child: Text(
                        data.title,
                        style: tt.h2.copyWith(fontWeight: FontWeight.w800),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const VGap(AppSpacing.sm),
                    Text(
                      data.subtitle,
                      style: tt.muted.copyWith(height: 1.5),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _OnboardingFooter extends StatelessWidget {
  const _OnboardingFooter({
    required this.pageCount,
    required this.currentPage,
    required this.primaryLabel,
    required this.isFinishing,
    required this.onSelectPage,
    required this.onPrimaryPressed,
  });

  final int pageCount;
  final int currentPage;
  final String primaryLabel;
  final bool isFinishing;
  final ValueChanged<int> onSelectPage;
  final VoidCallback onPrimaryPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.sm,
        AppSpacing.gutter,
        AppSpacing.xl,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppBreakpoint.formMaxWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _PageIndicators(
                count: pageCount,
                currentIndex: currentPage,
                onSelect: onSelectPage,
              ),
              const VGap(AppSpacing.lg),
              AppPrimaryButton(
                label: primaryLabel,
                isLoading: isFinishing,
                onPressed: isFinishing ? null : onPrimaryPressed,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PageIndicators extends StatelessWidget {
  const _PageIndicators({
    required this.count,
    required this.currentIndex,
    required this.onSelect,
  });

  final int count;
  final int currentIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        final isActive = index == currentIndex;
        return Semantics(
          button: true,
          selected: isActive,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onSelect(index),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xxs,
                  vertical: AppSpacing.xs,
                ),
                child: AnimatedContainer(
                  duration: AppMotion.fast,
                  curve: AppMotion.smooth,
                  height: AppSpacing.xs,
                  width: isActive ? 28 : AppSpacing.xs,
                  decoration: BoxDecoration(
                    color: isActive
                        ? scheme.primary
                        : scheme.mutedForeground.withValues(alpha: .35),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
