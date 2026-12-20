import 'package:flutter/services.dart' show HapticFeedback, SystemMouseCursors;
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../app/theme/index.dart';
import '../../../core/localization/locale_controller.dart';
import '../../../core/localization/theme_controller.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/app_select.dart';
import '../../../core/widgets/app_spacing.dart';
import '../../../core/widgets/dashboard_widgets.dart';
import '../../../core/widgets/error_feedback.dart';
import '../../../data/models/user.dart' show UserPreferences;
import '../../../l10n/translations/strings.g.dart';
import '../../viewmodels/user_viewmodel.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _selectedLanguage = 'en';
  String _selectedDistanceUnit = 'km';
  String _selectedCurrency = 'TND';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final preferences = context.read<LocaleController>();
    _selectedLanguage = preferences.locale.languageCode;
    _selectedDistanceUnit = preferences.distanceUnit;
    _selectedCurrency = preferences.currency;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final user = context.read<UserViewModel>().user;
      if (user != null) {
        final userPreferences = user.preferences;
        setState(() {
          _selectedLanguage = userPreferences.language;
          _selectedDistanceUnit = userPreferences.distanceUnit;
          _selectedCurrency = userPreferences.currency;
        });
        await context.read<LocaleController>().updatePreferences(
          language: userPreferences.language,
          distanceUnit: userPreferences.distanceUnit,
          currency: userPreferences.currency,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final userVM = context.watch<UserViewModel>();
    final themeCtrl = context.watch<ThemeController>();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    Widget wrapMotion(Widget child, {int delayMs = 0}) {
      if (reduceMotion) return child;
      return child
          .animate(delay: delayMs.ms)
          .fadeIn(duration: AppMotion.fast)
          .slideY(begin: .03, end: 0, curve: AppMotion.enter);
    }

    return AppScaffold(
      title: t.profile.settings,
      leading: AppButton(
        isText: true,
        width: AppIconSize.hero,
        height: AppIconSize.hero,
        onPressed: () => context.pop(),
        child: const HugeIcon(
          icon: HugeIcons.strokeRoundedArrowLeft01,
          size: AppIconSize.md,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          AppSpacing.md,
          AppSpacing.gutter,
          AppSpacing.giant * 2,
        ),
        children: [
          SectionHeader(title: t.profile.appearance),
          wrapMotion(
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconBadge(
                        size: 36,
                        iconWidget: HugeIcon(
                          icon: HugeIcons.strokeRoundedPaintBoard,
                          size: AppIconSize.sm,
                          color: ShadTheme.of(context).colorScheme.primary,
                        ),
                      ),
                      const HGap(AppSpacing.sm),
                      Text(
                        t.profile.theme,
                        style: ShadTheme.of(
                          context,
                        ).textTheme.small.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const VGap(AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: _ThemeSwatchCard(
                          label: t.profile.themeWhite,
                          scheme: lightScheme(),
                          selected:
                              themeCtrl.preference == ThemePreference.white,
                          onTap: () => _selectTheme(ThemePreference.white),
                        ),
                      ),
                      const HGap(AppSpacing.sm),
                      Expanded(
                        child: _ThemeSwatchCard(
                          label: t.profile.themeBlack,
                          scheme: darkScheme(),
                          selected:
                              themeCtrl.preference == ThemePreference.black,
                          onTap: () => _selectTheme(ThemePreference.black),
                        ),
                      ),
                      const HGap(AppSpacing.sm),
                      Expanded(
                        child: _ThemeSwatchCard(
                          label: t.profile.themeNightOwl,
                          scheme: nightScheme(),
                          selected:
                              themeCtrl.preference == ThemePreference.nightOwl,
                          onTap: () => _selectTheme(ThemePreference.nightOwl),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const VGap(AppSpacing.xl),
          SectionHeader(title: t.profile.preferences),
          wrapMotion(
            _tile(
              context,
              t.profile.language,
              HugeIcons.strokeRoundedLanguageCircle,
              LabeledSelect<String>(
                value: _selectedLanguage,
                items: [
                  ('en', t.profile.english),
                  ('fr', t.profile.french),
                  ('ar', t.profile.arabic),
                ],
                onChanged: (v) => _updatePreference(language: v),
              ),
            ),
            delayMs: 40,
          ),
          const VGap(AppSpacing.md),
          wrapMotion(
            _tile(
              context,
              t.profile.distanceUnit,
              HugeIcons.strokeRoundedRoad01,
              LabeledSelect<String>(
                value: _selectedDistanceUnit,
                items: [
                  ('km', t.profile.kilometers),
                  ('mi', t.profile.miles),
                ],
                onChanged: (v) => _updatePreference(distanceUnit: v),
              ),
            ),
            delayMs: 80,
          ),
          const VGap(AppSpacing.md),
          wrapMotion(
            _tile(
              context,
              t.profile.currency,
              HugeIcons.strokeRoundedMoney01,
              LabeledSelect<String>(
                value: _selectedCurrency,
                items: [
                  ('TND', t.profile.tunisianDinar),
                  ('EUR', t.profile.euro),
                  ('USD', t.profile.usDollar),
                ],
                onChanged: (v) => _updatePreference(currency: v),
              ),
            ),
            delayMs: 120,
          ),
          ErrorFeedback(error: userVM.error),
          const VGap(AppSpacing.xl),
        ],
      ),
    );
  }

  void _selectTheme(ThemePreference preference) {
    HapticFeedback.selectionClick();
    context.read<ThemeController>().setPreference(preference);
  }

  Widget _tile(BuildContext context, String label, dynamic icon, Widget child) {
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconBadge(
                size: 36,
                iconWidget: HugeIcon(
                  icon: icon,
                  size: AppIconSize.sm,
                  color: scheme.primary,
                ),
              ),
              const HGap(AppSpacing.sm),
              Text(
                label,
                style: tt.small.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const VGap(AppSpacing.md),
          child,
        ],
      ),
    );
  }

  Future<void> _updatePreference({
    String? language,
    String? distanceUnit,
    String? currency,
  }) async {
    if (_isLoading) return;
    final localeController = context.read<LocaleController>();
    final userVM = context.read<UserViewModel>();
    setState(() {
      if (language != null) _selectedLanguage = language;
      if (distanceUnit != null) _selectedDistanceUnit = distanceUnit;
      if (currency != null) _selectedCurrency = currency;
      _isLoading = true;
    });
    try {
      await localeController.updatePreferences(
        language: language,
        distanceUnit: distanceUnit,
        currency: currency,
      );
      final prefs = UserPreferences(
        language: _selectedLanguage,
        distanceUnit: _selectedDistanceUnit,
        currency: _selectedCurrency,
      );
      await userVM.updatePreferences(prefs);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}

class _ThemeSwatchCard extends StatelessWidget {
  const _ThemeSwatchCard({
    required this.label,
    required this.scheme,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final ShadColorScheme scheme;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final activeScheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: AppMotion.fast,
          padding: const EdgeInsets.all(AppSpacing.xs),
          decoration: BoxDecoration(
            color: selected
                ? activeScheme.primary.withValues(alpha: 0.08)
                : activeScheme.muted.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: selected ? activeScheme.primary : activeScheme.border,
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Column(
            children: [
              Container(
                height: 54,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: scheme.background,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(color: scheme.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: 24,
                          height: 6,
                          decoration: BoxDecoration(
                            color: scheme.foreground.withValues(alpha: 0.75),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                        ),
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: scheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      height: 18,
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      decoration: BoxDecoration(
                        color: scheme.card,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: scheme.border),
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          width: 22,
                          height: 4,
                          decoration: BoxDecoration(
                            color: scheme.primary,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const VGap(AppSpacing.xs),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tt.small.copyWith(
                  fontSize: AppTextScale.muted,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: selected
                      ? activeScheme.primary
                      : activeScheme.foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
