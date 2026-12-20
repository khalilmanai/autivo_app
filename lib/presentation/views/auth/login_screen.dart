import 'package:flutter/services.dart'
    show
        AutofillHints,
        HapticFeedback,
        SystemMouseCursors,
        TextInput,
        TextInputAction;
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../app/theme/index.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/app_spacing.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/curved_background.dart';
import '../../../core/widgets/error_feedback.dart';
import '../../../di.dart';
import '../../../l10n/translations/strings.g.dart';
import '../../viewmodels/auth_viewmodel.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _prefillEmail();
  }

  Future<void> _prefillEmail() async {
    final email = await getIt<SecureStorageService>().getUserEmail();
    if (!mounted || email == null || email.isEmpty) return;
    if (_emailController.text.isEmpty) {
      _emailController.text = email;
      // Returning user: move focus directly to the password field.
      _passwordFocus.requestFocus();
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final authVM = context.read<AuthViewModel>();
    if (authVM.isLoading) return;
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      HapticFeedback.lightImpact();
      return;
    }

    final ok = await authVM.login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
    if (!mounted) return;

    if (ok) {
      TextInput.finishAutofillContext();
      context.go('/');
    } else {
      HapticFeedback.mediumImpact();
    }
  }

  void _togglePasswordVisibility() {
    HapticFeedback.selectionClick();
    setState(() => _obscurePassword = !_obscurePassword);
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final authVM = context.watch<AuthViewModel>();
    final scheme = ShadTheme.of(context).colorScheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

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
                          child: _EntranceContainer(
                            reduceMotion: reduceMotion,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _LoginHeader(
                                  title: t.common.appTitle,
                                  subtitle: t.auth.welcomeBack,
                                ),
                                const VGap(AppSpacing.lg),
                                _LoginFormCard(
                                  formKey: _formKey,
                                  emailController: _emailController,
                                  passwordController: _passwordController,
                                  emailFocus: _emailFocus,
                                  passwordFocus: _passwordFocus,
                                  obscurePassword: _obscurePassword,
                                  isLoading: authVM.isLoading,
                                  error: authVM.error,
                                  onToggleObscure: _togglePasswordVisibility,
                                  onForgotPassword: () =>
                                      context.push('/forgot-password'),
                                  onSubmit: _submit,
                                ),
                                const VGap(AppSpacing.lg),
                                _SignUpFooter(
                                  prompt: t.auth.dontHaveAccount,
                                  actionLabel: t.auth.signUp,
                                  onSignUp: authVM.isLoading
                                      ? null
                                      : () => context.push('/register'),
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
}

class _EntranceContainer extends StatelessWidget {
  const _EntranceContainer({required this.reduceMotion, required this.child});

  final bool reduceMotion;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (reduceMotion) return child;

    return child
        .animate()
        .fadeIn(duration: 320.ms, curve: Curves.easeOut)
        .slideY(
          begin: .04,
          end: 0,
          duration: 320.ms,
          curve: Curves.easeOutCubic,
        );
  }
}

class _LoginHeader extends StatelessWidget {
  const _LoginHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    final tt = theme.textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Hero(
            tag: 'app_logo',
            child: AppLogo(size: 56),
          ),
          const VGap(AppSpacing.md),
          Semantics(
            header: true,
            child: Text(
              title,
              style: tt.h1.copyWith(
                color: scheme.foreground,
                fontWeight: FontWeight.w800,
                fontSize: 36,
                height: 1.12,
                letterSpacing: -0.9,
              ),
              textAlign: TextAlign.start,
            ),
          ),
          const VGap(AppSpacing.xs),
          Text(
            subtitle,
            style: tt.muted.copyWith(
              color: scheme.mutedForeground,
              fontSize: 15,
              height: 1.45,
            ),
            textAlign: TextAlign.start,
          ),
        ],
      ),
    );
  }
}

class _LoginFormCard extends StatelessWidget {
  const _LoginFormCard({
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.emailFocus,
    required this.passwordFocus,
    required this.obscurePassword,
    required this.isLoading,
    required this.error,
    required this.onToggleObscure,
    required this.onForgotPassword,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final FocusNode emailFocus;
  final FocusNode passwordFocus;
  final bool obscurePassword;
  final bool isLoading;
  final Object? error;
  final VoidCallback onToggleObscure;
  final VoidCallback onForgotPassword;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    final tt = theme.textTheme;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: AutofillGroup(
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AbsorbPointer(
                absorbing: isLoading,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 180),
                  opacity: isLoading ? 0.65 : 1.0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppTextField(
                        controller: emailController,
                        focusNode: emailFocus,
                        label: t.auth.email,
                        hint: 'you@example.com',
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [
                          AutofillHints.username,
                          AutofillHints.email,
                        ],
                        validator: Validators.email,
                        onSubmitted: (_) => passwordFocus.requestFocus(),
                        prefixIcon: _FieldPrefixIcon(
                          icon: HugeIcons.strokeRoundedMail01,
                          color: scheme.mutedForeground,
                        ),
                      ),
                      const VGap(AppSpacing.md),
                      AppTextField(
                        controller: passwordController,
                        focusNode: passwordFocus,
                        label: t.auth.password,
                        hint: '••••••••',
                        obscureText: obscurePassword,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.password],
                        validator: Validators.password,
                        onSubmitted: (_) => onSubmit(),
                        prefixIcon: _FieldPrefixIcon(
                          icon: HugeIcons.strokeRoundedLockPassword,
                          color: scheme.mutedForeground,
                        ),
                        suffixIcon: _PasswordVisibilityToggle(
                          obscurePassword: obscurePassword,
                          onTap: onToggleObscure,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const VGap(AppSpacing.xs),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: AppButton(
                  isText: true,
                  onPressed: isLoading ? null : onForgotPassword,
                  child: Text(
                    t.auth.forgotPassword,
                    style: tt.small.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.1,
                    ),
                  ),
                ),
              ),
              _FormErrorSlot(error: error),
              const VGap(AppSpacing.md),
              AppPrimaryButton(
                label: t.auth.signIn,
                onPressed: isLoading ? null : onSubmit,
                isLoading: isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldPrefixIcon extends StatelessWidget {
  const _FieldPrefixIcon({required this.icon, required this.color});

  final dynamic icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: AppSpacing.sm,
        end: AppSpacing.xs,
      ),
      child: HugeIcon(icon: icon, size: AppIconSize.sm, color: color),
    );
  }
}

class _FormErrorSlot extends StatelessWidget {
  const _FormErrorSlot({required this.error});

  final Object? error;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        child: error == null
            ? const SizedBox.shrink()
            : Padding(
                key: ValueKey(error),
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: ErrorFeedback(error: error),
              ),
      ),
    );
  }
}

class _PasswordVisibilityToggle extends StatelessWidget {
  const _PasswordVisibilityToggle({
    required this.obscurePassword,
    required this.onTap,
  });

  final bool obscurePassword;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;

    return Semantics(
      button: true,
      toggled: !obscurePassword,
      label: obscurePassword ? 'Show password' : 'Hide password',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 150),
              child: HugeIcon(
                key: ValueKey(obscurePassword),
                icon: obscurePassword
                    ? HugeIcons.strokeRoundedView
                    : HugeIcons.strokeRoundedViewOffSlash,
                size: AppIconSize.sm,
                color: scheme.mutedForeground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SignUpFooter extends StatelessWidget {
  const _SignUpFooter({
    required this.prompt,
    required this.actionLabel,
    required this.onSignUp,
  });

  final String prompt;
  final String actionLabel;
  final VoidCallback? onSignUp;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    final tt = theme.textTheme;

    return Column(
      children: [
        Container(
          height: 1,
          margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          color: scheme.border.withValues(alpha: 0.45),
        ),
        const VGap(AppSpacing.md),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.xxs,
          children: [
            Text(
              prompt,
              style: tt.muted.copyWith(
                fontSize: 14,
                color: scheme.mutedForeground,
              ),
            ),
            AppButton(
              isText: true,
              onPressed: onSignUp,
              child: Text(
                actionLabel,
                style: tt.small.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.1,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
