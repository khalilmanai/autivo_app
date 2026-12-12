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
    _selectedLanguage = context.read<LocaleController>().locale.languageCode;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<UserViewModel>().user;
      if (user != null) {
        setState(() {
          _selectedLanguage = user.preferences.language;
          _selectedDistanceUnit = user.preferences.distanceUnit;
          _selectedCurrency = user.preferences.currency;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final userVM = context.watch<UserViewModel>();
    final themeCtrl = context.watch<ThemeController>();
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;

    return AppScaffold(
      title: t.profile.settings,
      leading: AppButton(
        isText: true,
        width: 40,
        height: 40,
        onPressed: () => context.pop(),
        child: const HugeIcon(
          icon: HugeIcons.strokeRoundedArrowLeft01,
          size: 20,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.gutter),
        children: [
          Text(
            t.profile.appearance,
            style: tt.large.copyWith(fontWeight: FontWeight.w800),
          ).animate().fadeIn(duration: 220.ms),
          const VGap(AppSpacing.sm),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    HugeIcon(
                      icon: HugeIcons.strokeRoundedPaintBoard,
                      size: 18,
                      color: scheme.primary,
                    ),
                    const HGap(8),
                    Text(
                      t.profile.theme,
                      style: tt.small.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const VGap(AppSpacing.md),
                LabeledSelect<ThemePreference>(
                  value: themeCtrl.preference,
                  items: [
                    (ThemePreference.white, t.profile.themeWhite),
                    (ThemePreference.black, t.profile.themeBlack),
                    (ThemePreference.nightOwl, t.profile.themeNightOwl),
                  ],
                  onChanged: (value) =>
                      context.read<ThemeController>().setPreference(value),
                ),
              ],
            ),
          ).animate(delay: 40.ms).fadeIn().slideY(begin: .04, end: 0),
          const VGap(AppSpacing.xl),
          Text(
            t.profile.preferences,
            style: tt.large.copyWith(fontWeight: FontWeight.w800),
          ),
          const VGap(AppSpacing.sm),
          _tile(
            context,
            t.profile.language,
            HugeIcons.strokeRoundedLanguageCircle,
            _select(_selectedLanguage, [
              ('en', t.profile.english),
              ('fr', t.profile.french),
              ('ar', t.profile.arabic),
            ], (v) => _updatePreference(language: v)),
          ).animate(delay: 80.ms).fadeIn(),
          const VGap(AppSpacing.md),
          _tile(
            context,
            t.profile.distanceUnit,
            HugeIcons.strokeRoundedRoad01,
            _select(_selectedDistanceUnit, [
              ('km', t.profile.kilometers),
              ('mi', t.profile.miles),
            ], (v) => _updatePreference(distanceUnit: v)),
          ).animate(delay: 120.ms).fadeIn(),
          const VGap(AppSpacing.md),
          _tile(
            context,
            t.profile.currency,
            HugeIcons.strokeRoundedMoney01,
            _select(_selectedCurrency, [
              ('TND', t.profile.tunisianDinar),
              ('EUR', t.profile.euro),
              ('USD', t.profile.usDollar),
            ], (v) => _updatePreference(currency: v)),
          ).animate(delay: 160.ms).fadeIn(),
          ErrorFeedback(error: userVM.error),
          const VGap(AppSpacing.xl),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, String label, dynamic icon, Widget child) {
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              HugeIcon(icon: icon, size: 18, color: scheme.primary),
              const HGap(8),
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

  Widget _select(
    String value,
    List<(String, String)> items,
    ValueChanged<String> onChanged,
  ) => LabeledSelect<String>(value: value, items: items, onChanged: onChanged);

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
      // Apply the language locally first so the UI switches immediately and
      // survives offline/server failures. The preference is still synced below.
      if (language != null) await localeController.setLocale(Locale(language));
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
