import 'package:flutter/services.dart'
    show AutofillHints, HapticFeedback, TextInput, TextInputAction;
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../app/theme/index.dart';
import '../../../core/localization/locale_controller.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_select.dart';
import '../../../core/widgets/app_spacing.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/curved_background.dart';
import '../../../core/widgets/error_feedback.dart';
import '../../../data/models/user.dart' show UserPreferences;
import '../../../l10n/translations/strings.g.dart';
import '../../viewmodels/auth_viewmodel.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  String _selectedLanguage = 'en';
  String _selectedDistanceUnit = 'km';
  String _selectedCurrency = 'TND';
  double _passwordStrength = 0;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _selectedLanguage = context.read<LocaleController>().locale.languageCode;
    _passwordController.addListener(_syncPasswordStrength);
  }

  void _syncPasswordStrength() {
    if (!mounted) return;
    setState(
      () => _passwordStrength = _scorePassword(_passwordController.text),
    );
  }

  static double _scorePassword(String value) {
    if (value.isEmpty) return 0;
    var checks = 0;
    if (value.length >= 8) checks++;
    if (value.length >= 12) checks++;
    if (value.contains(RegExp('[a-z]'))) checks++;
    if (value.contains(RegExp('[A-Z]'))) checks++;
    if (value.contains(RegExp('[0-9]'))) checks++;
    if (value.contains(RegExp('[^A-Za-z0-9]'))) checks++;
    return checks / 6;
  }

  String _strengthLabel(Translations t) {
    if (_passwordStrength == 0 || _passwordStrength < 0.34) {
      return t.garage.poor;
    }
    if (_passwordStrength < 0.67) return t.garage.fair;
    if (_passwordStrength < 1) return t.garage.good;
    return t.garage.excellent;
  }

  Color _strengthColor(ShadColorScheme colors) {
    if (_passwordStrength == 0 || _passwordStrength < 0.34) {
      return colors.destructive;
    }
    if (_passwordStrength < 0.67) return StatusColors.maintenance;
    if (_passwordStrength < 1) return colors.primary;
    return StatusColors.active;
  }

  @override
  void dispose() {
    _passwordController.removeListener(_syncPasswordStrength);
    for (final c in [
      _firstNameController,
      _lastNameController,
      _emailController,
      _passwordController,
      _confirmPasswordController,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final authVM = context.watch<AuthViewModel>();
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    Widget entrance(Widget child) => reduceMotion
        ? child
        : child
              .animate()
              .fadeIn(duration: AppMotion.normal, curve: AppMotion.enter)
              .slideY(
                begin: .035,
                end: 0,
                duration: AppMotion.normal,
                curve: AppMotion.enter,
              );

    return ColoredBox(
      color: scheme.background,
      child: CurvedBackground(
        enableAnimation: false,
        child: SafeArea(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => FocusScope.of(context).unfocus(),
            child: Padding(
              padding: EdgeInsets.only(bottom: bottomInset),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final minHeight =
                      (constraints.maxHeight - (AppSpacing.gutter * 2)).clamp(
                        0.0,
                        double.infinity,
                      );

                  return SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.all(AppSpacing.gutter),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: minHeight),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: AppBreakpoint.formMaxWidth,
                          ),
                          child: entrance(
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: AppButton(
                                    isText: true,
                                    width: AppIconSize.hero,
                                    height: AppIconSize.hero,
                                    onPressed: () => context.pop(),
                                    child: const HugeIcon(
                                      icon: HugeIcons.strokeRoundedArrowLeft01,
                                      size: AppIconSize.md,
                                    ),
                                  ),
                                ),
                                const VGap(AppSpacing.md),
                                _RegisterHeader(
                                  title: t.auth.signUp,
                                  subtitle: t.profile.appDescription,
                                  isAnimated: !reduceMotion,
                                ),
                                const VGap(AppSpacing.xl),
                                AppCard(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.lg,
                                    vertical: AppSpacing.xl,
                                  ),
                                  showGlow: true,
                                  child: AutofillGroup(
                                    child: Form(
                                      key: _formKey,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          _responsivePair(
                                            context,
                                            first: AppTextField(
                                              controller: _firstNameController,
                                              label: t.auth.firstName,
                                              textInputAction:
                                                  TextInputAction.next,
                                              autofillHints: const [
                                                AutofillHints.givenName,
                                              ],
                                              validator: (value) =>
                                                  Validators.name(
                                                    value,
                                                    fieldName: t.auth.firstName,
                                                  ),
                                              prefixIcon: _fieldIcon(
                                                HugeIcons.strokeRoundedUser,
                                                scheme,
                                              ),
                                            ),
                                            second: AppTextField(
                                              controller: _lastNameController,
                                              label: t.auth.lastName,
                                              textInputAction:
                                                  TextInputAction.next,
                                              autofillHints: const [
                                                AutofillHints.familyName,
                                              ],
                                              validator: (value) =>
                                                  Validators.name(
                                                    value,
                                                    fieldName: t.auth.lastName,
                                                  ),
                                              prefixIcon: _fieldIcon(
                                                HugeIcons.strokeRoundedUser,
                                                scheme,
                                              ),
                                            ),
                                          ),
                                          const VGap(AppSpacing.md),
                                          AppTextField(
                                            controller: _emailController,
                                            label: t.auth.email,
                                            hint: 'you@example.com',
                                            keyboardType:
                                                TextInputType.emailAddress,
                                            textInputAction:
                                                TextInputAction.next,
                                            autofillHints: const [
                                              AutofillHints.email,
                                              AutofillHints.username,
                                            ],
                                            validator: Validators.email,
                                            prefixIcon: _fieldIcon(
                                              HugeIcons.strokeRoundedMail01,
                                              scheme,
                                            ),
                                          ),
                                          const VGap(AppSpacing.md),
                                          AppTextField(
                                            obscureText: _obscurePassword,
                                            controller: _passwordController,
                                            label: t.auth.password,
                                            hint: '••••••••',
                                            textInputAction:
                                                TextInputAction.next,
                                            autofillHints: const [
                                              AutofillHints.newPassword,
                                            ],
                                            validator: Validators.password,
                                            prefixIcon: _fieldIcon(
                                              HugeIcons
                                                  .strokeRoundedLockPassword,
                                              scheme,
                                            ),
                                            suffixIcon: _passwordToggle(scheme),
                                          ),
                                          const VGap(AppSpacing.sm),
                                          _PasswordStrengthMeter(
                                            value: _passwordStrength,
                                            label:
                                                '${t.profile.security}: ${_strengthLabel(t)}',
                                            color: _strengthColor(scheme),
                                          ),
                                          const VGap(AppSpacing.md),
                                          AppTextField(
                                            obscureText: _obscurePassword,
                                            controller:
                                                _confirmPasswordController,
                                            label: t.auth.confirmPassword,
                                            hint: '••••••••',
                                            textInputAction:
                                                TextInputAction.done,
                                            autofillHints: const [
                                              AutofillHints.newPassword,
                                            ],
                                            onFieldSubmitted: (_) => _submit(),
                                            validator: (value) =>
                                                Validators.confirmPassword(
                                                  value,
                                                  _passwordController.text,
                                                ),
                                            prefixIcon: _fieldIcon(
                                              HugeIcons.strokeRoundedLockKey,
                                              scheme,
                                            ),
                                            suffixIcon: _passwordToggle(scheme),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const VGap(AppSpacing.md),
                                AppCard(
                                  padding: const EdgeInsets.all(AppSpacing.lg),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        t.profile.preferences,
                                        style: tt.large.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const VGap(AppSpacing.md),
                                      LabeledSelect<String>(
                                        label: t.profile.language,
                                        value: _selectedLanguage,
                                        items: [
                                          ('en', t.profile.english),
                                          ('fr', t.profile.french),
                                          ('ar', t.profile.arabic),
                                        ],
                                        onChanged: (value) {
                                          setState(
                                            () => _selectedLanguage = value,
                                          );
                                          context
                                              .read<LocaleController>()
                                              .setLocale(Locale(value));
                                        },
                                      ),
                                      const VGap(AppSpacing.md),
                                      _responsivePair(
                                        context,
                                        first: LabeledSelect<String>(
                                          label: t.profile.distanceUnit,
                                          value: _selectedDistanceUnit,
                                          items: [
                                            ('km', t.profile.kilometers),
                                            ('mi', t.profile.miles),
                                          ],
                                          onChanged: (value) => setState(
                                            () => _selectedDistanceUnit = value,
                                          ),
                                        ),
                                        second: LabeledSelect<String>(
                                          label: t.profile.currency,
                                          value: _selectedCurrency,
                                          items: [
                                            ('TND', t.profile.tunisianDinar),
                                            ('EUR', t.profile.euro),
                                            ('USD', t.profile.usDollar),
                                          ],
                                          onChanged: (value) => setState(
                                            () => _selectedCurrency = value,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                AnimatedSize(
                                  duration: AppMotion.fast,
                                  curve: AppMotion.enter,
                                  child: authVM.error == null
                                      ? const SizedBox.shrink()
                                      : Padding(
                                          padding: const EdgeInsets.only(
                                            top: AppSpacing.md,
                                          ),
                                          child: ErrorFeedback(
                                            error: authVM.error,
                                          ),
                                        ),
                                ),
                                const VGap(AppSpacing.lg),
                                AppPrimaryButton(
                                  label: t.auth.signUp,
                                  onPressed: authVM.isLoading ? null : _submit,
                                  isLoading: authVM.isLoading,
                                ),
                                const VGap(AppSpacing.lg),
                                _RegisterFooter(
                                  prompt: t.auth.alreadyHaveAccount,
                                  actionLabel: t.auth.signIn,
                                  onSignIn: authVM.isLoading
                                      ? null
                                      : () => context.pop(),
                                ),
                              ],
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
        ),
      ),
    );
  }

  Widget _fieldIcon(dynamic icon, ShadColorScheme scheme) => Padding(
    padding: const EdgeInsetsDirectional.only(
      start: AppSpacing.sm,
      end: AppSpacing.xs,
    ),
    child: HugeIcon(
      icon: icon,
      size: AppIconSize.sm,
      color: scheme.mutedForeground,
    ),
  );

  Widget _passwordToggle(ShadColorScheme scheme) => AppButton(
    isText: true,
    width: AppSpacing.huge,
    height: AppSpacing.huge,
    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
    child: HugeIcon(
      icon: _obscurePassword
          ? HugeIcons.strokeRoundedView
          : HugeIcons.strokeRoundedViewOffSlash,
      size: AppIconSize.sm,
      color: scheme.mutedForeground,
    ),
  );

  Widget _responsivePair(
    BuildContext context, {
    required Widget first,
    required Widget second,
  }) {
    final width = MediaQuery.sizeOf(context).width - (AppSpacing.gutter * 2);
    if (width >= 440) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: first),
          const HGap(AppSpacing.md),
          Expanded(child: second),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [first, const VGap(AppSpacing.md), second],
    );
  }

  Future<void> _submit() async {
    final authVM = context.read<AuthViewModel>();
    if (authVM.isLoading) return;
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      HapticFeedback.lightImpact();
      return;
    }
    final preferences = UserPreferences(
      language: _selectedLanguage,
      distanceUnit: _selectedDistanceUnit,
      currency: _selectedCurrency,
    );
    final success = await authVM.register(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      preferences: preferences,
    );
    if (!mounted) return;
    if (!success) {
      HapticFeedback.mediumImpact();
      return;
    }
    TextInput.finishAutofillContext();
    context.read<LocaleController>().setLocale(Locale(_selectedLanguage));
    context.go('/');
  }
}

class _RegisterHeader extends StatelessWidget {
  const _RegisterHeader({
    required this.title,
    required this.subtitle,
    required this.isAnimated,
  });

  final String title;
  final String subtitle;
  final bool isAnimated;

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;

    Widget artwork = SizedBox(
      width: 64,
      height: 64,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: scheme.primary.withValues(alpha: .3),
                width: 1.5,
              ),
            ),
          ),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.primary.withValues(alpha: .12),
              border: Border.all(color: scheme.primary.withValues(alpha: .18)),
            ),
          ),
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.primary,
              boxShadow: [
                BoxShadow(
                  color: scheme.primary.withValues(alpha: .28),
                  blurRadius: 12,
                  spreadRadius: 3,
                ),
              ],
            ),
          ),
        ],
      ),
    );
    if (isAnimated) {
      artwork = artwork
          .animate()
          .fadeIn(duration: AppMotion.normal)
          .scale(
            begin: const Offset(.82, .82),
            end: const Offset(1, 1),
            curve: AppMotion.emphasized,
          )
          .rotate(begin: -.06, end: 0, duration: AppMotion.slow);
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: tt.h1.copyWith(
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1,
                    height: 1.05,
                  ),
                ),
              ),
              const VGap(AppSpacing.xs),
              Text(
                subtitle,
                style: tt.muted.copyWith(fontSize: 16, height: 1.45),
              ),
            ],
          ),
        ),
        const HGap(AppSpacing.sm),
        ExcludeSemantics(child: artwork),
      ],
    );
  }
}

class _PasswordStrengthMeter extends StatelessWidget {
  const _PasswordStrengthMeter({
    required this.value,
    required this.label,
    required this.color,
  });

  final double value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;
    final activeSegments = (value.clamp(0.0, 1.0) * 4).ceil();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (var i = 0; i < 4; i++) ...[
              if (i > 0) const HGap(AppSpacing.xxs),
              Expanded(
                child: AnimatedContainer(
                  duration: AppMotion.fast,
                  curve: AppMotion.enter,
                  height: 5,
                  decoration: BoxDecoration(
                    color: i < activeSegments ? color : scheme.muted,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              ),
            ],
          ],
        ),
        const VGap(AppSpacing.xs),
        AnimatedSwitcher(
          duration: AppMotion.fast,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              label,
              key: ValueKey(label),
              style: tt.small.copyWith(color: color, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }
}

class _RegisterFooter extends StatelessWidget {
  const _RegisterFooter({
    required this.prompt,
    required this.actionLabel,
    required this.onSignIn,
  });

  final String prompt;
  final String actionLabel;
  final VoidCallback? onSignIn;

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.xxs,
      children: [
        Text(prompt, style: tt.muted.copyWith(fontSize: 15)),
        AppButton(
          isText: true,
          onPressed: onSignIn,
          child: Text(
            actionLabel,
            style: TextStyle(
              color: scheme.primary,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}
